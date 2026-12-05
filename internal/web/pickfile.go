package web

// 原生文件选择器（服务端弹窗）。
//
// 为什么由服务端弹：浏览器拿不到本机绝对路径 —— <input type=file> 只给 File，
// showOpenFilePicker() 只给 handle，而 TT 要的是能写进配置、能交给 CLI 的 "D:\..."。
// 服务端弹还顺带覆盖了两个版本：桌面版（Electron 壳）与浏览器版共用这一条路，
// 壳里一条 IPC 都不用加；插件页将来经 Host API 走的也是同一个原语。
//
// 为什么不用 PowerShell：/api/pickdir 原来是 `Shell.Application.BrowseForFolder`，
// 每次点按钮都要起一个 powershell.exe（秒级），中文路径还得单独设控制台编码。
// zenity 是纯 Go（无 cgo），Windows 上直接 CoCreateInstance 出 IFileDialog ——
// 与资源管理器同款对话框，面包屑、快捷访问、OneDrive、网络位置、多选、保存框都在。
//
// 已知代价：**主题跟的是系统，不是 tt 的应用内主题**。系统浅色时框一定是浅的，
// 哪怕 tt 用暗色；反过来也一样。要跟应用主题得调 uxtheme 的未公开导出
// SetPreferredAppMode（Electron 替它的窗口做了，tt 这个纯 Go 进程没有）——
// 为一个对话框去碰未公开导出不值，先接受这种不一致。
//
// 分辨率（模糊）不是 zenity 的问题：Go 编出来的 exe 没有 DPI manifest，
// 系统会按 96 DPI 渲染再整体位图放大，125%/150% 缩放下字就糊了 —— 见 prepareDialog。

import (
	"context"
	"errors"
	"fmt"
	"log"
	"net/http"
	"os"
	"path/filepath"
	"strings"
	"sync"

	"github.com/ncruces/zenity"
)

const (
	pickTitleMax = 80  // 标题最长这么多个字：再长在标题栏里也看不全
	pickExtMax   = 12  // 一次最多 12 个扩展名
	pickExtLen   = 16  // 单个扩展名最长 16 个字符
	pickPathMax  = 260 // MAX_PATH：超长的初值直接忽略，不让对话框卡在奇怪位置
)

// pickMu 同一时刻只允许一个原生对话框：连点两次不该叠出两个系统窗口，
// 后到的请求直接 409（前端按"已经在选"处理）。选文件与选文件夹共用这一把锁 ——
// 对用户来说"系统选择窗口"本来就只有一类。
var pickMu sync.Mutex

// pickRequest 一次选择请求。默认是"选一个已存在的文件"，其余形态靠开关。
type pickRequest struct {
	Title   string
	Exts    []string // 扩展名，带不带点、"*." 都行；空 = 不筛选
	Initial string   // 初值：目录 → 打开位置；文件 → 预填文件名
	Multi   bool     // 多选（与 Save 互斥）
	Save    bool     // 保存框
	Dir     bool     // 选目录
}

// pickAnswer 用户的选择结果。Canceled 为真时其余字段无意义。
type pickAnswer struct {
	Path     string
	Paths    []string
	Canceled bool
}

// pickResp POST /api/fs/pick 与 POST /api/pickdir 的响应。
//
// 取消**不是错误**：ok=true + canceled=true，前端据此安静地收起界面，不弹 toast。
type pickResp struct {
	OK       bool     `json:"ok"`
	Path     string   `json:"path,omitempty"`
	Paths    []string `json:"paths,omitempty"`
	Canceled bool     `json:"canceled,omitempty"`
}

// hFsPick 在本机弹出系统文件选择器（POST /api/fs/pick）。
//
// 安全边界与 /api/fs/list、/api/pickdir 一致：它能读到用户文件系统的路径，
// 而且对话框开着的时候这个请求一直占着，所以只接受本机回环请求
// （含 Host 校验，挡 DNS rebinding）。
func (s *Server) hFsPick(w http.ResponseWriter, r *http.Request) {
	if !isLoopback(r.RemoteAddr) || !hostIsLocal(r) {
		writeErr(w, http.StatusForbidden, fmt.Errorf("/api/fs/pick 只接受本机请求"))
		return
	}
	var req struct {
		Title   string   `json:"title"`
		Exts    []string `json:"exts"`
		Initial string   `json:"initial"`
		Multi   bool     `json:"multi"`
		Save    bool     `json:"save"`
	}
	if err := decodeBody(r, &req); err != nil {
		writeErr(w, http.StatusBadRequest, err)
		return
	}
	// 保存框没有"多选"：两个都给是调用方写错了，不去猜它想要哪个
	if req.Multi && req.Save {
		writeErr(w, http.StatusBadRequest, fmt.Errorf("multi 与 save 不能同时为 true"))
		return
	}
	if len(req.Exts) > pickExtMax {
		writeErr(w, http.StatusBadRequest, fmt.Errorf("扩展名最多 %d 个", pickExtMax))
		return
	}
	if !pickMu.TryLock() {
		writeErr(w, http.StatusConflict, fmt.Errorf("选择器已经打开，请在系统窗口里选完或取消"))
		return
	}
	defer pickMu.Unlock()

	ans, err := pickOnce(r.Context(), pickRequest{
		Title:   req.Title,
		Exts:    req.Exts,
		Initial: req.Initial,
		Multi:   req.Multi,
		Save:    req.Save,
	})
	if err != nil {
		writeErr(w, http.StatusInternalServerError, err)
		return
	}
	resp := pickResp{OK: true}
	switch {
	case ans.Canceled:
		resp.Canceled = true
	case len(ans.Paths) > 0:
		resp.Paths = ans.Paths
	case ans.Path != "":
		resp.Path = ans.Path
	default:
		resp.Canceled = true
	}
	writeJSON(w, http.StatusOK, resp)
}

// pickOnce 弹一次系统对话框，直到用户选完或取消。
//
// 调用方必须先持有 pickMu。ctx 一断（前端断开/页面关闭）会尽力把对话框关掉；
// 关不掉时对话框还在屏幕上，锁也就还占着 —— 下一个请求会拿到 409，这与现实一致，
// 不是挂死。
func pickOnce(ctx context.Context, req pickRequest) (pickAnswer, error) {
	if !zenity.IsAvailable() {
		return pickAnswer{}, fmt.Errorf("当前平台没有可用的系统选择器（Linux 需要先安装 zenity）")
	}
	// DPI：不声明的话 125%/150% 缩放下对话框是糊的（见 prepareDialog）。
	prepareDialog()

	opts := []zenity.Option{zenity.Title(pickTitle(req)), zenity.Context(ctx)}
	if filters := pickFilters(req.Exts); filters != nil {
		opts = append(opts, filters)
	}
	if initial := pickInitial(req.Initial, req.Dir); initial != "" {
		opts = append(opts, zenity.Filename(initial))
	}
	if req.Dir {
		opts = append(opts, zenity.Directory())
	}
	if req.Save {
		opts = append(opts, zenity.ConfirmOverwrite())
	}

	// 属主窗口让对话框是"这个窗口"的模态子窗。但有些环境里 IFileDialog::Show
	// 不接受外来窗口当属主，会直接返回 E_FAIL（实测：受限令牌/跨上下文时）——
	// 所以失败就退回无属主再弹一次：观感差一档，但用户至少拿得到对话框。
	if hwnd, ok := foregroundWindow(); ok {
		ans, err := showPick(req, append(opts, zenity.Attach(hwnd)))
		if err == nil || canceled(err) {
			return ans, nil
		}
		log.Printf("[tt] 对话框不接受属主窗口（%v），改为无属主弹出", err)
	}
	return showPick(req, opts)
}

// showPick 按请求形态调对应的 zenity 入口，并统一错误口径。
func showPick(req pickRequest, opts []zenity.Option) (pickAnswer, error) {
	var ans pickAnswer
	var err error
	switch {
	case req.Save:
		ans.Path, err = zenity.SelectFileSave(opts...)
	case req.Multi:
		ans.Paths, err = zenity.SelectFileMultiple(opts...)
	default:
		ans.Path, err = zenity.SelectFile(opts...)
	}
	if err == nil {
		return ans, nil
	}
	if canceled(err) {
		// 用户点了取消，或页面先走了（ctx 一断 zenity 会尽力关掉对话框）：不是错误
		return pickAnswer{Canceled: true}, nil
	}
	return pickAnswer{}, err
}

// canceled 区分"用户/调用方不要了"与"真出错"。
func canceled(err error) bool {
	return errors.Is(err, zenity.ErrCanceled) ||
		errors.Is(err, context.Canceled) ||
		errors.Is(err, context.DeadlineExceeded)
}

// pickTitle 定标题：调用方给了就用，没给按形态给一个中文默认值。
func pickTitle(req pickRequest) string {
	if t := strings.TrimSpace(req.Title); t != "" {
		return clampRunes(t, pickTitleMax)
	}
	switch {
	case req.Save:
		return "保存文件"
	case req.Dir:
		return "选择文件夹"
	default:
		return "选择文件"
	}
}

// clampRunes 截到 max 个字符：按字符而不是字节，中文标题不会被切成半个字。
func clampRunes(s string, max int) string {
	r := []rune(s)
	if len(r) <= max {
		return s
	}
	return string(r[:max])
}

// pickFilters 把 ["docx", "*.XLSX"] 变成系统对话框的筛选器；没有可用的扩展名时
// 返回 nil（不筛选 = 所有文件）。
//
// 筛选只是帮着找文件，**不是安全边界**：用户仍可在对话框里切到"所有文件"，
// 所以拿到路径后该校验扩展名的调用方还得自己校验。
func pickFilters(exts []string) zenity.FileFilters {
	pats := make([]string, 0, len(exts))
	for _, raw := range exts {
		e := strings.ToLower(strings.TrimSpace(raw))
		e = strings.TrimPrefix(e, "*.")
		e = strings.TrimPrefix(e, ".")
		if e == "" || len(e) > pickExtLen {
			continue
		}
		ok := true
		for _, r := range e {
			if (r < 'a' || r > 'z') && (r < '0' || r > '9') {
				ok = false
				break
			}
		}
		if !ok {
			continue
		}
		pats = append(pats, "*."+e)
	}
	if len(pats) == 0 {
		return nil
	}
	return zenity.FileFilters{
		{Name: "可选文件", Patterns: pats},
		{Name: "所有文件", Patterns: []string{"*"}},
	}
}

// pickInitial 把请求里的初值规整成"对话框能直接定位"的形态。
//
// zenity 对 Filename 的处理是：存在的目录 → 当成打开位置；否则拆成 目录+文件名，
// 目录存在就把文件名预填进输入框。于是：
//   - 存在的路径原样给（目录就开在里面，文件就把文件名预填）；
//   - 不存在但父目录存在 → 原样给（保存框要靠这个预填文件名）；
//   - 父目录也不存在、或者要选的是目录 → 上溯到最近的已存在目录，
//     否则 IFileDialog 的 SetFolder 会失败，对话框停在上次的位置，看起来像没吃初值。
func pickInitial(p string, wantDir bool) string {
	p = strings.TrimSpace(p)
	if p == "" || !filepath.IsAbs(p) || len(p) > pickPathMax {
		return ""
	}
	if st, err := os.Stat(p); err == nil {
		if wantDir && !st.IsDir() {
			return filepath.Dir(p)
		}
		return p
	}
	if !wantDir {
		if parent := filepath.Dir(p); parent != p {
			if st, err := os.Stat(parent); err == nil && st.IsDir() {
				return p
			}
		}
	}
	// p 本身不存在：从它的父目录开始向上找第一个存在的目录。
	dir := filepath.Dir(p)
	for {
		if st, err := os.Stat(dir); err == nil && st.IsDir() {
			return dir
		}
		parent := filepath.Dir(dir)
		if parent == dir {
			return ""
		}
		dir = parent
	}
}
