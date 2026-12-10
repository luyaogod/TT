package devdata

import (
	"context"
	"errors"
	"strings"
	"testing"

	"github.com/luyaogod/TT/pkg/erpdb"
)

// revTable 是只认 dzaf010 等值条件的假来源 —— 只为验证"先 c 后 s"与"取哪一行"。
// 复用 fakeTable 不行：它不按 where 过滤，两条线会互相污染，测出来的是假绿。
type revTable struct {
	rows  [][]string // 列序见 revCols
	where []string
	err   error
}

var revCols = []string{"DZAF001", "DZAF005", "DZAF010", "DZAF002", "DZAF003", "DZAF004"}

func (t *revTable) Query(_ context.Context, _ string, where string, _ []string, _ TableMeta, fn erpdb.RowFunc) error {
	t.where = append(t.where, where)
	if t.err != nil {
		return t.err
	}
	if err := fn(revCols, nil); err != nil {
		return err
	}
	for _, r := range t.rows {
		if strings.Contains(where, "dzaf010 = 'c'") && !strings.EqualFold(r[2], "c") {
			continue
		}
		if strings.Contains(where, "dzaf010 = 's'") && !strings.EqualFold(r[2], "s") {
			continue
		}
		if err := fn(revCols, r); err != nil {
			return err
		}
	}
	return nil
}

func (t *revTable) CountRows(context.Context, string) (int64, error)        { return 0, nil }
func (t *revTable) OrderColumns(context.Context, string) ([]string, error)  { return nil, nil }
func (t *revTable) TableColumns(context.Context, string) (TableMeta, error) { return TableMeta{}, nil }
func (t *revTable) Close()                                                  {}

func revRow(identity, construct, spec, code string) []string {
	return []string{"axcq513", "M", identity, construct, spec, code}
}

// 客制线有资料时，只查 c 就返回，不该再去碰 s。
func TestLookupRevision_PrefersCustom(t *testing.T) {
	src := &revTable{rows: [][]string{
		revRow("c", "2", "2", "2"),
		revRow("c", "3", "3", "3"),
		revRow("s", "91", "18", "91"),
	}}
	rev, err := LookupRevision(context.Background(), src, "axcq513", "M")
	if err != nil {
		t.Fatalf("LookupRevision: %v", err)
	}
	if rev == nil || rev.Identity != "c" || rev.Construct != 3 || rev.Spec != 3 || rev.Code != 3 {
		t.Fatalf("rev = %+v，期望 c/3/3/3", rev)
	}
	if len(src.where) != 1 {
		t.Fatalf("查询次数 %d，期望 1（客制命中就不该再查标准）：%v", len(src.where), src.where)
	}
	if !strings.Contains(src.where[0], "dzaf001 = 'axcq513'") || !strings.Contains(src.where[0], "dzaf005 = 'M'") {
		t.Fatalf("where 条件不对：%s", src.where[0])
	}
}

// 客制线没有资料时回落标准线。
func TestLookupRevision_FallsBackToStandard(t *testing.T) {
	src := &revTable{rows: [][]string{revRow("s", "91", "18", "91")}}
	rev, err := LookupRevision(context.Background(), src, "axcq513", "m")
	if err != nil {
		t.Fatalf("LookupRevision: %v", err)
	}
	if rev == nil || rev.Identity != "s" || rev.Code != 91 {
		t.Fatalf("rev = %+v，期望 s/91", rev)
	}
	if len(src.where) != 2 {
		t.Fatalf("查询次数 %d，期望 2（c 落空后再查 s）", len(src.where))
	}
}

// 钉住语义：取"建构版号最大"的那一行，而不是 max(dzaf004)。
// 构造一个反例 —— 建构版号 2 的行程式版号 99，建构版号 5 的行程式版号 7。
func TestLookupRevision_TakesMaxConstructRowNotMaxCode(t *testing.T) {
	src := &revTable{rows: [][]string{
		revRow("c", "2", "2", "99"),
		revRow("c", "5", "6", "7"),
	}}
	rev, err := LookupRevision(context.Background(), src, "axcq513", "M")
	if err != nil {
		t.Fatalf("LookupRevision: %v", err)
	}
	if rev == nil || rev.Construct != 5 || rev.Spec != 6 || rev.Code != 7 {
		t.Fatalf("rev = %+v，期望 construct=5/spec=6/code=7（不是 max code 99）", rev)
	}
}

// 两条线都没有：返回 (nil,nil)，不是错误。
func TestLookupRevision_NotFound(t *testing.T) {
	src := &revTable{}
	rev, err := LookupRevision(context.Background(), src, "axcq513", "M")
	if err != nil || rev != nil {
		t.Fatalf("期望 (nil,nil)，实得 (%+v,%v)", rev, err)
	}
}

func TestLookupRevision_Validation(t *testing.T) {
	ctx := context.Background()
	if _, err := LookupRevision(ctx, &revTable{}, "AXCQ513", "M"); err == nil {
		t.Error("大写程序名应当报错")
	}
	if _, err := LookupRevision(ctx, &revTable{}, "axcq513", ""); err == nil {
		t.Error("缺建构类型应当报错")
	}
	if _, err := LookupRevision(ctx, &revTable{}, "axcq513", "很长很长的类型"); err == nil {
		t.Error("非法建构类型应当报错")
	}
	if _, err := LookupRevision(ctx, nil, "axcq513", "M"); err == nil {
		t.Error("nil 来源应当报错")
	}
}

func TestLookupRevision_QueryError(t *testing.T) {
	src := &revTable{err: errors.New("ORA-00942")}
	if _, err := LookupRevision(context.Background(), src, "axcq513", "M"); err == nil {
		t.Fatal("查询失败应当向上抛")
	}
}

func TestTapRel(t *testing.T) {
	if got := TapRel(nil); got != "" {
		t.Fatalf("nil manifest → %q", got)
	}
	m := &Manifest{Files: []FileEntry{
		{Role: "4gl", Rel: "src/axcq513.4gl"},
		{Role: "tap", Rel: "dzx/axcq513.tap"},
	}}
	if got := TapRel(m); got != "dzx/axcq513.tap" {
		t.Fatalf("TapRel = %q", got)
	}
}
