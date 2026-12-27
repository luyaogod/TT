package web

import (
	"encoding/json"
	"errors"
	"fmt"
	"io"
	"net/http"
	"os"
	"path/filepath"
	"strconv"
	"strings"
	"time"
	"unicode"

	"github.com/luyaogod/TT/internal/config"
)

// ── 站点的导出 / 导入 ──
//
// 这是"把一台环境搬到另一台机器"的落盘格式:单个站点导出一个 JSON 文件,
// 全部站点导出成一个包含 sites 数组的 JSON 文件;导入直接上传这些 JSON 文件。
// **两个端点都不改配置** —— 导入只把候选交回前端,落盘仍走唯一的 PUT /api/hosts
// (那条路上有改名迁移、校验、保留未知字段等一整套)。
//
// 文件为什么要包一层 kind/schemaVersion,而不是直接吐一个 NamedSsh:
// 这种文件会被用户手工搬来搬去、落到任意目录里,导入端需要一句话判断"这是不是 TT 的
// 站点文件",而不是拿形状去猜;版本号则给以后的字段演进留门。
const (
	siteFileKind    = "tt-site"
	siteBundleKind  = "tt-sites"
	siteFileVersion = 1
	// siteFileMaxBytes 单个上传文件的上限。全部站点的导出文件也走这个上限;
	// 站点配置正常只有几 KB,留到 8 MiB 是为了容纳站点很多、ENT 清单较长的配置。
	siteFileMaxBytes = 8 << 20
	// siteImportMaxBodyBytes 是一次上传请求体的上限,避免一次拖入太多文件把内存吃满。
	siteImportMaxBodyBytes = 32 << 20
	// siteImportMaxFiles 一次最多上传多少个文件。一个文件里还可以有多个站点(全部导出格式)。
	siteImportMaxFiles = 200
	// siteAllFileName 是「导出全部」的固定文件名,再导出一次会刷新同一份文件。
	siteAllFileName = "tt-sites.json"
)

type siteFile struct {
	Kind          string          `json:"kind"`
	SchemaVersion int             `json:"schemaVersion"`
	ExportedAt    string          `json:"exportedAt,omitempty"`
	Site          config.NamedSsh `json:"site"`
}

type siteBundle struct {
	Kind          string            `json:"kind"`
	SchemaVersion int               `json:"schemaVersion"`
	ExportedAt    string            `json:"exportedAt,omitempty"`
	Sites         []config.NamedSsh `json:"sites"`
}

type siteExportReq struct {
	Name string `json:"name"`
	Dir  string `json:"dir"`
	All  bool   `json:"all"`
}

// hHostsExport 把站点导出成 JSON 文件。
//
// 单个站点写 <dir>/<站点名>.json;All=true 时把整份环境清单写
// <dir>/tt-sites.json。两种文件都能被 /api/hosts/import 原样读回。
//
// 数据源是**磁盘上的配置**:设置页的改动是自动保存的,若导出时还在保存窗口里,
// 前端会把按钮置灰(与镜像目录那几行同一套 isDirty 判断),所以这里不读表单。
//
// 注意:文件里含 SSH/数据库口令(与 config.json 同等级),因此落盘用 0600。
func (s *Server) hHostsExport(w http.ResponseWriter, r *http.Request) {
	var req siteExportReq
	if err := decodeBody(r, &req); err != nil {
		writeErr(w, http.StatusBadRequest, err)
		return
	}
	name := strings.TrimSpace(req.Name)
	if !req.All && name == "" {
		writeErr(w, http.StatusBadRequest, fmt.Errorf("没有选中环境"))
		return
	}
	dir, err := requireDir(req.Dir, "导出目录")
	if err != nil {
		writeErr(w, http.StatusBadRequest, err)
		return
	}

	cfgPath, err := s.configPath(false)
	if err != nil {
		writeErr(w, http.StatusNotFound, err)
		return
	}
	root, err := config.Load(cfgPath)
	if err != nil {
		writeErr(w, http.StatusInternalServerError, err)
		return
	}

	var payload any
	var target string
	count := 0
	exportedAt := time.Now().Format(time.RFC3339)
	if req.All {
		count = len(root.Hosts.SSHs)
		if count == 0 {
			writeErr(w, http.StatusBadRequest, fmt.Errorf("没有可导出的环境"))
			return
		}
		payload = siteBundle{
			Kind:          siteBundleKind,
			SchemaVersion: siteFileVersion,
			ExportedAt:    exportedAt,
			Sites:         root.Hosts.SSHs,
		}
		target = filepath.Join(dir, siteAllFileName)
	} else {
		var site *config.NamedSsh
		for i := range root.Hosts.SSHs {
			if root.Hosts.SSHs[i].Name == name {
				site = &root.Hosts.SSHs[i]
				break
			}
		}
		if site == nil {
			writeErr(w, http.StatusNotFound, fmt.Errorf("环境不存在: %s", name))
			return
		}
		count = 1
		payload = siteFile{
			Kind:          siteFileKind,
			SchemaVersion: siteFileVersion,
			ExportedAt:    exportedAt,
			Site:          *site,
		}
		target = filepath.Join(dir, siteFileName(name))
	}

	b, err := json.MarshalIndent(payload, "", "  ")
	if err != nil {
		writeErr(w, http.StatusInternalServerError, err)
		return
	}
	// 同名导出到同一目录 = 刷新那份文件,所以直接覆盖(前端会提示落地路径)。
	if err := os.WriteFile(target, append(b, '\n'), 0o600); err != nil {
		writeErr(w, http.StatusInternalServerError, fmt.Errorf("写文件失败: %w", err))
		return
	}
	writeJSON(w, http.StatusOK, map[string]any{
		"ok": true, "path": target, "bytes": len(b), "count": count,
	})
}

// siteImportItem 一个候选站点。Error 非空 = 这一项读不成一个站点(照样回给前端,
// 由它列出来告诉用户"哪一项为什么没进来",而不是静默跳过)。
//
// ID 是本次响应内的唯一键:一个全部导出文件里可能有多个站点,前端拿它做勾选键,
// 不能拿文件名顶替(同一个文件名会出现多次)。
type siteImportItem struct {
	ID    string           `json:"id"`
	File  string           `json:"file"`
	Site  *config.NamedSsh `json:"site,omitempty"`
	Error string           `json:"error,omitempty"`
}

// hHostsImport 接收上传的站点 JSON 文件,返回候选清单(**不写配置**)。
//
// 请求必须是 multipart/form-data,文件放在 files 字段里(可多个)。支持三种形状:
//   - 单个导出文件 {kind:"tt-site", schemaVersion, site:{...}};
//   - 全部导出文件 {kind:"tt-sites", schemaVersion, sites:[{...}, ...]};
//   - 用户手写/从别处拷来的裸站点对象(只要有 name/host/user)。
//
// 扩展名不对、JSON 非法、缺必填字段都只让对应项带 error,其余文件照常回候选。
func (s *Server) hHostsImport(w http.ResponseWriter, r *http.Request) {
	r.Body = http.MaxBytesReader(w, r.Body, siteImportMaxBodyBytes)
	if err := r.ParseMultipartForm(siteImportMaxBodyBytes); err != nil {
		var tooLarge *http.MaxBytesError
		if errors.As(err, &tooLarge) {
			writeErr(w, http.StatusRequestEntityTooLarge,
				fmt.Errorf("文件总大小超过 %d MB，请分批导入", siteImportMaxBodyBytes>>20))
			return
		}
		writeErr(w, http.StatusBadRequest, fmt.Errorf("请直接上传 JSON 文件: %w", err))
		return
	}
	if r.MultipartForm != nil {
		defer r.MultipartForm.RemoveAll()
	}
	if r.MultipartForm == nil {
		writeErr(w, http.StatusBadRequest, fmt.Errorf("请直接上传 JSON 文件"))
		return
	}
	headers := r.MultipartForm.File["files"]
	if len(headers) == 0 {
		writeErr(w, http.StatusBadRequest, fmt.Errorf("先选择至少一个 JSON 文件"))
		return
	}
	if len(headers) > siteImportMaxFiles {
		writeErr(w, http.StatusBadRequest, fmt.Errorf("一次最多上传 %d 个文件", siteImportMaxFiles))
		return
	}

	items := make([]siteImportItem, 0, len(headers))
	for _, fh := range headers {
		name := uploadFileName(fh.Filename)
		f, err := fh.Open()
		if err != nil {
			items = append(items, siteImportItem{File: name, Error: fmt.Sprintf("读不到文件: %v", err)})
			continue
		}
		b, readErr := io.ReadAll(io.LimitReader(f, siteFileMaxBytes+1))
		_ = f.Close()
		if readErr != nil {
			items = append(items, siteImportItem{File: name, Error: fmt.Sprintf("读不到文件: %v", readErr)})
			continue
		}
		items = append(items, parseUploadedSiteFile(name, b)...)
	}
	for i := range items {
		items[i].ID = strconv.Itoa(i)
	}
	writeJSON(w, http.StatusOK, map[string]any{"ok": true, "sites": items})
}

// uploadFileName 只留浏览器上传时的显示文件名,不把任何路径拼进响应或磁盘路径。
func uploadFileName(raw string) string {
	name := filepath.Base(strings.ReplaceAll(strings.TrimSpace(raw), "\\", "/"))
	if name == "" || name == "." {
		return "site.json"
	}
	return name
}

// parseUploadedSiteFile 校验并解析一个上传文件。
//
// 返回的是候选列表(而不是单个站点):全部导出文件里有多个站点。解析失败返回带
// Error 的单个候选项,让调用方把它列给用户看。
func parseUploadedSiteFile(file string, b []byte) []siteImportItem {
	fail := func(msg string) []siteImportItem {
		return []siteImportItem{{File: file, Error: msg}}
	}
	if !strings.EqualFold(filepath.Ext(file), ".json") {
		return fail("只支持 .json 文件")
	}
	if len(b) > siteFileMaxBytes {
		return fail(fmt.Sprintf("文件太大，单个文件不能超过 %d MB", siteFileMaxBytes>>20))
	}

	var root map[string]json.RawMessage
	if err := json.Unmarshal(b, &root); err != nil {
		return fail(fmt.Sprintf("不是合法 JSON: %v", err))
	}
	if len(root) == 0 {
		return fail("文件内容为空")
	}
	kind := ""
	if raw, ok := root["kind"]; ok {
		if err := json.Unmarshal(raw, &kind); err != nil {
			return fail("kind 字段不是字符串")
		}
	}
	// 老文件或手写文件可能省略 kind:带 site/sites 外壳的照样认,否则当裸站点对象。
	if kind == "" {
		if _, ok := root["sites"]; ok {
			kind = siteBundleKind
		} else if _, ok := root["site"]; ok {
			kind = siteFileKind
		}
	}

	switch kind {
	case siteBundleKind:
		return parseSiteBundle(file, b)
	case siteFileKind:
		var wrap siteFile
		if err := json.Unmarshal(b, &wrap); err != nil {
			return fail(fmt.Sprintf("站点文件格式不正确: %v", err))
		}
		if wrap.SchemaVersion > siteFileVersion {
			return fail(fmt.Sprintf("站点文件版本过高(schemaVersion=%d)，请升级 TT", wrap.SchemaVersion))
		}
		site := wrap.Site
		if err := normalizeSite(&site); err != nil {
			return fail(err.Error())
		}
		return []siteImportItem{{File: file, Site: &site}}
	case "":
		var site config.NamedSsh
		if err := json.Unmarshal(b, &site); err != nil {
			return fail(fmt.Sprintf("不是有效的站点对象: %v", err))
		}
		if err := normalizeSite(&site); err != nil {
			return fail(err.Error())
		}
		return []siteImportItem{{File: file, Site: &site}}
	default:
		return fail(fmt.Sprintf("不是 TT 站点文件(kind=%q)", kind))
	}
}

// parseSiteBundle 解析「导出全部」文件;其中某个站点坏了只影响那一项。
func parseSiteBundle(file string, b []byte) []siteImportItem {
	fail := func(msg string) []siteImportItem {
		return []siteImportItem{{File: file, Error: msg}}
	}
	var wrap struct {
		SchemaVersion int               `json:"schemaVersion"`
		Sites         []json.RawMessage `json:"sites"`
	}
	if err := json.Unmarshal(b, &wrap); err != nil {
		return fail(fmt.Sprintf("全部站点文件格式不正确: %v", err))
	}
	if wrap.SchemaVersion > siteFileVersion {
		return fail(fmt.Sprintf("站点文件版本过高(schemaVersion=%d)，请升级 TT", wrap.SchemaVersion))
	}
	if len(wrap.Sites) == 0 {
		return fail("没有可导入的站点")
	}
	items := make([]siteImportItem, 0, len(wrap.Sites))
	for i, raw := range wrap.Sites {
		var site config.NamedSsh
		if err := json.Unmarshal(raw, &site); err != nil {
			items = append(items, siteImportItem{File: file, Error: fmt.Sprintf("第 %d 个站点格式不正确: %v", i+1, err)})
			continue
		}
		if err := normalizeSite(&site); err != nil {
			items = append(items, siteImportItem{File: file, Error: fmt.Sprintf("第 %d 个站点: %v", i+1, err)})
			continue
		}
		items = append(items, siteImportItem{File: file, Site: &site})
	}
	return items
}

// normalizeSite 归一规则与设置页的表单同一口径:端口缺省 22、名字/地址/账号去空白后必须非空。
func normalizeSite(site *config.NamedSsh) error {
	site.Name = strings.TrimSpace(site.Name)
	site.Host = strings.TrimSpace(site.Host)
	site.User = strings.TrimSpace(site.User)
	site.Zone = strings.TrimSpace(site.Zone)
	site.Workspace = strings.TrimSpace(site.Workspace)
	site.MirrorDir = strings.TrimSpace(site.MirrorDir)
	site.DictDir = strings.TrimSpace(site.DictDir)
	if site.Name == "" {
		return fmt.Errorf("缺少环境名(name)")
	}
	if site.Host == "" {
		return fmt.Errorf("缺少服务器地址(host)")
	}
	if site.User == "" {
		return fmt.Errorf("缺少登录账号(user)")
	}
	if site.Port <= 0 || site.Port > 65535 {
		site.Port = 22
	}
	return nil
}

// requireDir 校验一个"用户选出来的目录":必须非空、存在、且真的是目录。
func requireDir(raw, what string) (string, error) {
	dir := strings.TrimSpace(raw)
	if dir == "" {
		return "", fmt.Errorf("先选一个%s", what)
	}
	st, err := os.Stat(dir)
	if err != nil {
		return "", fmt.Errorf("%s不存在或无法访问: %s", what, dir)
	}
	if !st.IsDir() {
		return "", fmt.Errorf("%s不是目录: %s", what, dir)
	}
	return dir, nil
}

// siteFileName 生成导出文件名:<站点名>.json,把路径分隔符与 Windows 非法字符换成 _。
//
// 站点名是用户输入的自由文本(可以叫 "109tst / 测试"),直接拼进路径不但会写错位置,
// 还可能越出所选目录 —— 所以这里只保留安全字符。
func siteFileName(name string) string {
	var b strings.Builder
	for _, r := range name {
		switch {
		case r == '/' || r == '\\' || r == ':' || r == '*' || r == '?' || r == '"' ||
			r == '<' || r == '>' || r == '|' || unicode.IsControl(r):
			b.WriteRune('_')
		default:
			b.WriteRune(r)
		}
	}
	out := strings.TrimSpace(b.String())
	out = strings.Trim(out, ".") // 别造出 "name." / 隐藏文件
	if out == "" {
		out = "site"
	}
	// 过长名字在 Windows 上会撞 MAX_PATH(目录本身也可能很深)。
	if r := []rune(out); len(r) > 64 {
		out = string(r[:64])
	}
	return out + ".json"
}
