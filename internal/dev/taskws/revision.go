package taskws

// 版次对照：把"工作区材料里 .tap 的 ver"与"服务器 dzaf_t 当前程式版次"摆在一起。
//
// 为什么要单独一块、而不是塞进 GetStatus：
//   - `tt dev status` 的契约明写着"不出网"（几十毫秒、打开即快）。给它加一次查库会毁掉这个性质；
//   - 所以拆成两半：**离线半边**（.tap 的 ver / type，纯读文件）在 GetStatus 里就算好，
//     **服务器半边**由 CLI 在显式 `--rev` 时补上。补不上就降级成 Note，不影响其它字段。
//
// 为什么值得单独做这一行：签出（adzp050）会让 dzaf_t 的建构版号 +1，而服务器 dzx/tap 里那份
// .tap 要等**上传成功**才更新 —— 这个窗口里任何本地打出的包都会被 adz-00222 拒（外层 adz-00152）。
// 机理见 `.agents/docs/t100/codegen/01-server/version-channel/README.md`。

import (
	"fmt"
	"os"
	"path/filepath"

	"github.com/luyaogod/TT/internal/devdata"
)

// RevisionStatus 是"包内版次 vs 服务器版次"的对照结果。
type RevisionStatus struct {
	// 离线半边：来自工作区材料里的 .tap（拿不到就没有值）。
	TapVer  int    `json:"tapVer,omitempty"`
	TapType string `json:"tapType,omitempty"`
	TapFile string `json:"tapFile,omitempty"`
	// 服务器半边：只有 --rev 并且查得到时才有值。
	Checked         bool   `json:"checked"`
	ServerIdentity  string `json:"serverIdentity,omitempty"`
	ServerConstruct int    `json:"serverConstruct,omitempty"`
	ServerSpec      int    `json:"serverSpec,omitempty"`
	ServerCode      int    `json:"serverCode,omitempty"`
	// Verdict 是一句人读结论（一致 / 已签出未上传 / 不一致）。
	Verdict string `json:"verdict,omitempty"`
	// Note 记"为什么没比成"（读不到 .tap、查库失败…）。
	Note string `json:"note,omitempty"`
}

// TapLocal 是从材料里的 .tap 读出来的根属性。
type TapLocal struct {
	Rel  string
	Ver  int
	Type string
}

// LocalTap 读工作区材料里的 .tap 根属性（ver / type）。
//
// 路径优先取材料清单登记的 tap 角色；清单缺失时按约定路径 dzx/<prog>.tap 兜底。
func LocalTap(materialsDir string, mf *devdata.Manifest, prog string) (TapLocal, bool) {
	if materialsDir == "" || prog == "" {
		return TapLocal{}, false
	}
	rel := devdata.TapRel(mf)
	if rel == "" {
		rel = filepath.ToSlash(filepath.Join("dzx", prog+".tap"))
	}
	data, err := os.ReadFile(filepath.Join(materialsDir, filepath.FromSlash(rel)))
	if err != nil {
		return TapLocal{}, false
	}
	out := TapLocal{Rel: rel}
	ver, ok := devdata.TapVer(data)
	if !ok {
		return TapLocal{Rel: rel}, false
	}
	out.Ver = ver
	if t, ok := devdata.TapAttr(data, "type"); ok {
		out.Type = t
	}
	return out, true
}

// AttachServerRevision 把服务器侧版次补进状态，并给出结论。
//
// rev == nil 表示"查得到库、但没有该程序的版次记录"（还没签出过），与"查库失败"是两件事：
// 前者写 Note，后者由调用方走 NoteRevisionError。
func AttachServerRevision(st *Status, rev *devdata.Revision) {
	if st == nil {
		return
	}
	if st.Revision == nil {
		st.Revision = &RevisionStatus{}
	}
	r := st.Revision
	r.Checked = true
	if rev == nil {
		r.Note = "服务器 dzaf_t 里没有该程序的版次记录（可能从未签出过）—— 无从比对"
		return
	}
	r.ServerIdentity = rev.Identity
	r.ServerConstruct = rev.Construct
	r.ServerSpec = rev.Spec
	r.ServerCode = rev.Code
	r.Verdict = revisionVerdict(r.TapVer, rev.Code)
}

// NoteRevisionError 在拿服务器版次失败时把原因记下来（不影响其它状态字段）。
func NoteRevisionError(st *Status, err error) {
	if st == nil || err == nil {
		return
	}
	if st.Revision == nil {
		st.Revision = &RevisionStatus{}
	}
	st.Revision.Note = "取服务器版次失败（不影响其它状态）：" + err.Error()
}

// revisionVerdict 是这一行的判据。
//
// "差 1" 单独成一句，因为它在真实协作里是**最常见**的情形（签出未上传），
// 而且正是 `adz-00152` 的成因；其余不一致多半是环境不对或材料过期，提示要不同。
func revisionVerdict(tapVer, serverVer int) string {
	switch {
	case tapVer <= 0:
		return "工作区材料里没有可读的 .tap 版次，无法比对"
	case serverVer <= 0:
		return "服务器版次为 0（异常），无法比对"
	case tapVer == serverVer:
		return fmt.Sprintf("一致（%d）", tapVer)
	case serverVer == tapVer+1:
		// 差 1 是最常见的形态，但成因有两个：签出后没上传（服务器在等这一版），
		// 或者材料本身就是旧的。两种都不该硬说成一种 —— 只说"上传会被拒"这个确定的结论。
		return fmt.Sprintf("包内比服务器少 1 版（%d vs %d）：多半是签出后还没上传，也可能材料过期；"+
			"此时上传会被 adz-00152/adz-00222 拒（先 tt dev update，或重新下载一份包）", tapVer, serverVer)
	default:
		return fmt.Sprintf("不一致：包内 %d、服务器 %d —— 材料可能过期（tt dev update），或包来自别的环境", tapVer, serverVer)
	}
}
