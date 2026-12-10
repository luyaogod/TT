package devdata

// dzaf_t 版次查询：回答"这个程序在服务器上现在是第几版"。
//
// 与 OnlineProgramVersion 的区别（别混用）：
//   - OnlineProgramVersion 查的是 DZAA_T（**设计资料**版次，用于材料新鲜度锚点）；
//   - 这里查的是 DZAF_T（**建构历程**版次），它才是上传时被比对的那个版次。
//
// 语义是对着服务器源码抄的，不是猜的：
//   - 先客制(c)后标准(s)：sadzp060_2.4gl:2041-2051（sadzp060_2_get_curr_ver_info）
//   - 先取 max(dzaf002) 建构版号，再取**那一行**的 003/004（等值取，不是 max(dzaf004)）：
//     sadzp200_ver.4gl:362-387（get_max_construct_version）+ 389-442（get_curr_sd/pr_version）
//   - 源码里 dzaf007/dzaf008 两个过滤是注释掉的（sadzp200_ver.4gl:379-380、434-435），这里同样不过滤
//
// 完整机理见 `.agents/docs/t100/codegen/01-server/version-channel/README.md` §1。

import (
	"context"
	"fmt"
	"regexp"
	"strings"
)

// Revision 是某程序"当前"的一套版次（建构版号最大的那一行）。
type Revision struct {
	Identity  string `json:"identity,omitempty"`  // c 客制 / s 标准
	Construct int    `json:"construct,omitempty"` // dzaf002 建构版号
	Spec      int    `json:"spec,omitempty"`      // dzaf003 规格版号（→ .tsd 的 ver）
	Code      int    `json:"code,omitempty"`      // dzaf004 程式版号（→ .tap 的 ver）
}

// reProgType 建构类型（dzaf005）：单字符为主（M/S/G/X/Q/F/B…），个别两位，统一按大写比。
var reProgType = regexp.MustCompile(`^[A-Z0-9]{1,2}$`)

// LookupRevision 取某程序当前版次：先客制(c)后标准(s)，各取建构版号最大的那一行。
//
// progType 是 dzaf005 建构类型（等于 .tap 根元素的 type 属性，如 "M"）。
// 查不到（该程序还没签出过）时返回 (nil, nil) —— 这不是错误。
func LookupRevision(ctx context.Context, src TableSource, prog, progType string) (*Revision, error) {
	prog = strings.TrimSpace(prog)
	if err := ValidProgName(prog); err != nil {
		return nil, err
	}
	progType = strings.ToUpper(strings.TrimSpace(progType))
	if progType == "" {
		return nil, fmt.Errorf("缺少建构类型（.tap 根元素的 type 属性），无法查 dzaf_t")
	}
	if !reProgType.MatchString(progType) {
		return nil, fmt.Errorf("建构类型 %q 不像 dzaf005 的取值（应为 1~2 位大写字母/数字）", progType)
	}
	if src == nil {
		return nil, fmt.Errorf("取版次失败：规格表来源不可用")
	}
	for _, identity := range []string{"c", "s"} {
		rev, err := lookupRevisionByIdentity(ctx, src, prog, progType, identity)
		if err != nil {
			return nil, err
		}
		if rev != nil {
			return rev, nil
		}
	}
	return nil, nil
}

// LookupRevisionForEnv 是给上层用的便捷入口：从 cfgPath+env 解析环境，再查 dzaf_t。
func LookupRevisionForEnv(ctx context.Context, cfgPath, env string, ent int, prog, progType string) (*Revision, error) {
	e, err := envInfo(cfgPath, env)
	if err != nil {
		return nil, err
	}
	src, err := OpenTableSource(ctx, e, ent)
	if err != nil {
		return nil, err
	}
	defer src.Close()
	return LookupRevision(ctx, src, prog, progType)
}

// lookupRevisionByIdentity 查一条线（c 或 s）里建构版号最大的那一行。
//
// 用 TableSource.Query 而不是拼裸 SQL：where 只承载格式化好的等值条件，
// 表名固定 "dzaf_t"，走的是与 mirror/fetch 同一条只读连接与分页路径。
func lookupRevisionByIdentity(ctx context.Context, src TableSource, prog, progType, identity string) (*Revision, error) {
	where := fmt.Sprintf("dzaf001 = '%s' AND dzaf005 = '%s' AND dzaf010 = '%s'", prog, progType, identity)

	iConstruct, iSpec, iCode := -1, -1, -1
	var (
		best  Revision
		found bool
	)
	err := src.Query(ctx, "dzaf_t", where, nil, TableMeta{}, func(cols []string, row []string) error {
		if row == nil { // 表头通知（空结果集也会来一次）
			for i, c := range cols {
				switch strings.ToLower(strings.TrimSpace(c)) {
				case "dzaf002":
					iConstruct = i
				case "dzaf003":
					iSpec = i
				case "dzaf004":
					iCode = i
				}
			}
			if iConstruct < 0 || iCode < 0 {
				return fmt.Errorf("dzaf_t 查询结果缺少 dzaf002/dzaf004 列（收到 %v）", cols)
			}
			return nil
		}
		cur := parseVersionCell(row, iConstruct)
		if !found || cur > best.Construct {
			found = true
			best.Construct = cur
			best.Spec = parseVersionCell(row, iSpec)
			best.Code = parseVersionCell(row, iCode)
		}
		return nil
	})
	if err != nil {
		return nil, err
	}
	if !found {
		return nil, nil
	}
	best.Identity = identity
	return &best, nil
}

// TapRel 取材料清单里 .tap 的相对路径（没有返回 ""）。
func TapRel(m *Manifest) string {
	if m == nil {
		return ""
	}
	rel, _ := relOfRole(m, "tap")
	return rel
}
