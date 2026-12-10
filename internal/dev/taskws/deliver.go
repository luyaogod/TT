package taskws

// 交付：把**已 apply** 的包复制到该环境的设计器工作区。
//
// 为什么要有这一步：设计器只肯打开**工作区目录之下**的包（`TzpManager.InCurrentWorkspace`
// 按目录前缀校验，否则抛 `NotInCurrentWorkspaceException`），而它自己的「下载程式包」默认
// 也落在工作区。`tt dev apply` 把包写回**任务工作区**的 `pkg/`，那里设计器不认；
// 所以"交付"就是一次纯文件复制：把成果放到设计器认得的位置，人再去按 F6 / F7。
//
// 三条不变量由代码守，不靠文档提醒：
//   - 只搬 apply 过的包（包内容与材料相同 = 还是基线，搬过去等于没做）；
//   - 视图有未落盘改动时拒绝（包里没有这些改动，交付出去会被当成"做完了"）；
//   - 目标已存在且内容不同时拒绝（设计器可能正开着它，覆盖会丢它的本地改动）。
//
// 不复制其它任何东西：材料、索引、视图都留在任务工作区里，设计器不需要也不该看到它们。

import (
	"errors"
	"fmt"
	"os"
	"path/filepath"
	"strings"

	"github.com/luyaogod/TT/internal/dev/store"
)

// DeliverDirName 是交付目标在设计器工作区下的子目录名。
//
// 刻意不放工作区根：设计器自己下载的包默认就叫 `<程序>(c).tzc`，落点也在工作区根，
// 直接同名覆盖会把用户正在编辑的那一份换掉。放进 `tt/` 子目录，两者天然不撞。
const DeliverDirName = "tt"

// 交付路径上的领域错误（CLI 据此映射退出码）。
var (
	// ErrNoWorkspaceDir 环境没有配工作区目录，或给的路径不是目录。
	ErrNoWorkspaceDir = errors.New("环境没有配工作区目录")
	// ErrNoPackage 工作区里没有包。
	ErrNoPackage = errors.New("工作区里没有包")
	// ErrNotApplied 包还没 apply 过（内容与材料相同 = 还是基线）。
	ErrNotApplied = errors.New("包还没 apply")
	// ErrDeliverExists 交付目标已存在且内容不同。
	ErrDeliverExists = errors.New("交付目标已存在")
)

// DeliverRequest 是一次交付的输入。
type DeliverRequest struct {
	// Dir 任务工作区根目录。
	Dir string
	// Env 环境名（只用于报告；空 = 用 task.json 里记的那个）。
	Env string
	// Workspace 设计器工作区目录（由调用方从环境配置解析；空 = 报 ErrNoWorkspaceDir）。
	Workspace string
	// Force 目标已存在也覆盖；视图有未落盘改动时也交付。
	Force bool
	// DryRun 只做校验与路径计算，不落盘。
	DryRun bool
}

// DeliverResult 是一次交付的结果。
type DeliverResult struct {
	Dir       string   `json:"dir"`
	Prog      string   `json:"prog"`
	Env       string   `json:"env"`
	Workspace string   `json:"workspace"`
	Package   string   `json:"package"`
	PkgSha256 string   `json:"pkgSha256"`
	Target    string   `json:"target"`
	Bytes     int64    `json:"bytes"`
	Overwrote bool     `json:"overwrote"`
	DryRun    bool     `json:"dryRun,omitempty"`
	Note      string   `json:"note,omitempty"`
	Warnings  []string `json:"warnings,omitempty"`
}

// Deliver 把已 apply 的包复制到 `<Workspace>/tt/` 下，文件名保持不变。
//
// 只读工作区：除了目标目录里的那一个文件，不写任何东西（DryRun 时一个文件都不写）。
func Deliver(req DeliverRequest) (*DeliverResult, error) {
	t, p, err := Load(req.Dir)
	if err != nil {
		return nil, err
	}
	env := strings.TrimSpace(req.Env)
	if env == "" {
		env = t.Env
	}

	ws, werr := resolveDeliverWorkspace(req.Workspace, env)
	if werr != nil {
		return nil, werr
	}

	st, serr := GetStatus(StatusRequest{Dir: p.Root})
	if serr != nil {
		return nil, serr
	}
	if !st.Pkg.Present {
		return nil, fmt.Errorf("%w：%s（先 tt dev update --full 重建，或重新 open）",
			ErrNoPackage, p.Pkg(t.Prog, identityOf(t)))
	}
	if st.Ws.Dirty && !req.Force {
		return nil, fmt.Errorf("%w：视图有未落盘的改动 —— 先 tt dev apply，否则交付的包里没有这些改动"+
			"（确认只交上一次 apply 的版本再加 --force）", ErrDirtyWorkspace)
	}
	if !st.Pkg.Modified {
		return nil, fmt.Errorf("%w：包内容与材料相同，它还是基线（交出去等于没做）。先 tt dev apply", ErrNotApplied)
	}
	if !st.Pkg.MatchesBase {
		return nil, fmt.Errorf("%w：包 %s ≠ 视图基线 %s —— 包被换过或工作区是复制来的。"+
			"先 tt dev relink，或把基线那份包放回来",
			ErrPackageMismatch, Short(st.Pkg.Sha256), Short(st.Ws.PkgSha))
	}

	targetDir := filepath.Join(ws, DeliverDirName)
	target := filepath.Join(targetDir, filepath.Base(st.Pkg.Path))
	res := &DeliverResult{
		Dir: p.Root, Prog: t.Prog, Env: env, Workspace: ws,
		Package: st.Pkg.Path, PkgSha256: st.Pkg.Sha256, Target: target,
		Bytes: st.Pkg.Bytes, DryRun: req.DryRun,
	}
	if st.Ws.Dirty {
		res.Warnings = append(res.Warnings,
			"视图有未落盘改动；本次交付的是上一次 apply 的包（--force）")
	}

	// 同内容 = 已交付过：不重写（别动设计器里那份的 mtime）。
	if info, ierr := os.Stat(target); ierr == nil {
		if info.IsDir() {
			return nil, fmt.Errorf("%w：%s 是个目录（不是包文件）—— 先清掉它再交付", ErrDeliverExists, target)
		}
		if sha, _ := pkgSha(target); sha != "" && sha == st.Pkg.Sha256 {
			res.Note = "目标已存在且内容相同，未改写"
			return res, nil
		}
		if !req.Force {
			return nil, fmt.Errorf("%w：%s\n  同名但内容不同 —— 确认要覆盖再加 --force"+
				"（设计器正开着它时别覆盖：它保存时会把这边的改动盖回去）", ErrDeliverExists, target)
		}
		res.Overwrote = true
	}

	if req.DryRun {
		res.Note = "演练：未落盘"
		return res, nil
	}

	if err := os.MkdirAll(targetDir, 0o755); err != nil {
		return nil, fmt.Errorf("建交付目录 %s 失败: %w", targetDir, err)
	}
	data, rerr := os.ReadFile(st.Pkg.Path)
	if rerr != nil {
		return nil, fmt.Errorf("读包 %s 失败: %w", st.Pkg.Path, rerr)
	}
	// 原子落盘：中途失败时目标文件要么是旧的，要么是完整的新包，不会出现半个包。
	if werr := store.AtomicWrite(target, data); werr != nil {
		return nil, fmt.Errorf("写交付目标 %s 失败: %w", target, werr)
	}
	return res, nil
}

// resolveDeliverWorkspace 把配置里的工作区目录收敛成可用的绝对路径。
//
// 缺配置（空）与配错（路径不存在/不是目录）分开说：前者去设置页补，后者说明工作区被删了或
// 指到了文件上 —— 两种都不是"包的问题"，不该让人去查包。
func resolveDeliverWorkspace(raw, env string) (string, error) {
	ws := strings.TrimSpace(raw)
	if ws == "" {
		return "", fmt.Errorf("%w（环境 %q）：设置页「站点管理 → 环境 → 工作区目录」，"+
			"或 `tt dev deliver --workspace <目录>`", ErrNoWorkspaceDir, env)
	}
	abs, err := filepath.Abs(ws)
	if err != nil {
		return "", fmt.Errorf("%w：%q 不是可用路径：%v", ErrNoWorkspaceDir, ws, err)
	}
	if info, serr := os.Stat(abs); serr != nil || !info.IsDir() {
		return "", fmt.Errorf("%w：%s 不是目录（环境 %q 的工作区目录配错了，或被删了）",
			ErrNoWorkspaceDir, abs, env)
	}
	return abs, nil
}
