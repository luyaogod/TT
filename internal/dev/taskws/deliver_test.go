package taskws

// Deliver 的测试：三条不变量（只搬 apply 过的、脏视图拒绝、不覆盖已存在的目标）各钉一条，
// 外加"目标同内容 = 幂等"与 dry-run 不落盘。
//
// 夹具沿用本包既有的整工作区构造（newFixture），"apply 过"的形态用
// `writePkg + Relink` 造 —— 与 update_chain_test 里那条一致：真实 apply 之后基线会跟着
// 更新，所以 `Modified && MatchesBase` 才是"可交付"。

import (
	"bytes"
	"errors"
	"os"
	"path/filepath"
	"strings"
	"testing"

	"github.com/luyaogod/TT/internal/dev/testutil"
)

// appliedFixture 造一个"apply 过"的工作区：包里是一版改动，视图基线已认它。
func appliedFixture(t *testing.T) *fixture {
	t.Helper()
	f := newFixture(t)
	f.writePkg(testutil.NormalEntriesWith(f.Prog, map[string]string{"env": "s"}))
	if _, err := Relink(RelinkRequest{Dir: f.Root}); err != nil {
		t.Fatalf("Relink（造 apply 后的基线）: %v", err)
	}
	if st := f.status(); !st.Pkg.Modified || !st.Pkg.MatchesBase {
		t.Fatalf("夹具不是「可交付」形态: %+v", st.Pkg)
	}
	return f
}

func deliverTarget(ws, prog string) string {
	return filepath.Join(ws, DeliverDirName, prog+"(c).tzc")
}

// TestDeliver_CopiesAppliedPackage: 正常交付 —— 只落一个文件，字节与工作区里的包相同。
func TestDeliver_CopiesAppliedPackage(t *testing.T) {
	f := appliedFixture(t)
	ws := t.TempDir()

	res, err := Deliver(DeliverRequest{Dir: f.Root, Env: "e", Workspace: ws})
	if err != nil {
		t.Fatalf("Deliver: %v", err)
	}
	want := deliverTarget(ws, f.Prog)
	if res.Target != want {
		t.Errorf("Target = %q，想要 %q", res.Target, want)
	}
	if res.Env != "e" || res.Prog != f.Prog || res.Workspace == "" {
		t.Errorf("身份字段 = %+v", res)
	}
	got, rerr := os.ReadFile(want)
	if rerr != nil {
		t.Fatalf("读交付目标: %v", rerr)
	}
	src, _ := os.ReadFile(res.Package)
	if !bytes.Equal(got, src) {
		t.Error("交付目标与包字节不同")
	}
	if res.Bytes != int64(len(src)) || res.Bytes != int64(len(got)) {
		t.Errorf("Bytes = %d，包 %d，目标 %d", res.Bytes, len(src), len(got))
	}
	if res.PkgSha256 == "" || res.Overwrote || res.Warnings != nil {
		t.Errorf("不该覆盖/不该有告警: %+v", res)
	}
}

// TestDeliver_RefusesUnapplied: 没 apply（包 = 基线）时拒绝 —— 交出去等于没做。
func TestDeliver_RefusesUnapplied(t *testing.T) {
	f := newFixture(t)
	ws := t.TempDir()

	if _, err := Deliver(DeliverRequest{Dir: f.Root, Workspace: ws}); !errors.Is(err, ErrNotApplied) {
		t.Fatalf("err = %v，想要 ErrNotApplied", err)
	}
	if _, err := os.Stat(deliverTarget(ws, f.Prog)); err == nil {
		t.Error("被拒的交付还是写了文件")
	}
}

// TestDeliver_RefusesDirtyView: 视图有未落盘改动 → 拒绝；--force 才交上一次 apply 的版本，
// 并且必须留下"包里没有这些改动"的告警（否则人以为全交了）。
func TestDeliver_RefusesDirtyView(t *testing.T) {
	f := appliedFixture(t)
	f.dirtyView()
	ws := t.TempDir()

	if _, err := Deliver(DeliverRequest{Dir: f.Root, Workspace: ws}); !errors.Is(err, ErrDirtyWorkspace) {
		t.Fatalf("err = %v，想要 ErrDirtyWorkspace", err)
	}
	res, err := Deliver(DeliverRequest{Dir: f.Root, Workspace: ws, Force: true})
	if err != nil {
		t.Fatalf("--force 交付: %v", err)
	}
	if len(res.Warnings) == 0 || !strings.Contains(strings.Join(res.Warnings, "；"), "未落盘") {
		t.Errorf("force 交付必须提醒包里没有未落盘改动: %+v", res.Warnings)
	}
}

// TestDeliver_RefusesMismatchedPackage: 包被换过（与视图基线对不上）→ 拒绝，指向 relink。
func TestDeliver_RefusesMismatchedPackage(t *testing.T) {
	f := newFixture(t)
	// 只换包、不 relink：等价于"别人给了一份包"，基线还是旧的。
	f.writePkg(testutil.NormalEntriesWith(f.Prog, map[string]string{"env": "s"}))
	ws := t.TempDir()

	if _, err := Deliver(DeliverRequest{Dir: f.Root, Workspace: ws}); !errors.Is(err, ErrPackageMismatch) {
		t.Fatalf("err = %v，想要 ErrPackageMismatch", err)
	}
}

// TestDeliver_RefusesExistingDifferent: 目标同名但内容不同 → 拒绝；--force 才覆盖。
func TestDeliver_RefusesExistingDifferent(t *testing.T) {
	f := appliedFixture(t)
	ws := t.TempDir()
	target := deliverTarget(ws, f.Prog)
	if err := os.MkdirAll(filepath.Dir(target), 0o755); err != nil {
		t.Fatal(err)
	}
	if err := os.WriteFile(target, []byte("旧的一份"), 0o644); err != nil {
		t.Fatal(err)
	}

	if _, err := Deliver(DeliverRequest{Dir: f.Root, Workspace: ws}); !errors.Is(err, ErrDeliverExists) {
		t.Fatalf("err = %v，想要 ErrDeliverExists", err)
	}
	if b, _ := os.ReadFile(target); string(b) != "旧的一份" {
		t.Error("被拒的交付改了目标文件")
	}

	res, err := Deliver(DeliverRequest{Dir: f.Root, Workspace: ws, Force: true})
	if err != nil {
		t.Fatalf("--force 交付: %v", err)
	}
	if !res.Overwrote {
		t.Error("--force 覆盖后 Overwrote 应为 true")
	}
	src, _ := os.ReadFile(res.Package)
	if b, _ := os.ReadFile(target); !bytes.Equal(b, src) {
		t.Error("--force 之后目标内容不是新包")
	}
}

// TestDeliver_SameTargetIsIdempotent: 同一份包再交付一次 = 什么都不写（别动设计器里那份）。
func TestDeliver_SameTargetIsIdempotent(t *testing.T) {
	f := appliedFixture(t)
	ws := t.TempDir()
	if _, err := Deliver(DeliverRequest{Dir: f.Root, Workspace: ws}); err != nil {
		t.Fatalf("第一次交付: %v", err)
	}
	before, err := os.Stat(deliverTarget(ws, f.Prog))
	if err != nil {
		t.Fatal(err)
	}

	res, derr := Deliver(DeliverRequest{Dir: f.Root, Workspace: ws})
	if derr != nil {
		t.Fatalf("第二次交付: %v", derr)
	}
	if res.Overwrote || !strings.Contains(res.Note, "未改写") {
		t.Errorf("同内容应幂等: %+v", res)
	}
	after, serr := os.Stat(deliverTarget(ws, f.Prog))
	if serr != nil {
		t.Fatal(serr)
	}
	if !after.ModTime().Equal(before.ModTime()) {
		t.Error("幂等交付改写了目标文件的 mtime")
	}
}

// TestDeliver_DryRunWritesNothing: 演练只算路径与校验，连 tt/ 目录都不建。
func TestDeliver_DryRunWritesNothing(t *testing.T) {
	f := appliedFixture(t)
	ws := t.TempDir()

	res, err := Deliver(DeliverRequest{Dir: f.Root, Workspace: ws, DryRun: true})
	if err != nil {
		t.Fatalf("dry-run: %v", err)
	}
	if !res.DryRun || res.Note == "" {
		t.Errorf("dry-run 结果 = %+v", res)
	}
	if _, serr := os.Stat(filepath.Join(ws, DeliverDirName)); serr == nil {
		t.Error("dry-run 建了交付目录")
	}
}

// TestDeliver_WorkspaceProblems: 没配 / 不存在 / 指到文件上 —— 都归 ErrNoWorkspaceDir，
// 且文案要能区分"去设置页配"和"配错了"。
func TestDeliver_WorkspaceProblems(t *testing.T) {
	f := newFixture(t)
	file := filepath.Join(t.TempDir(), "不是目录.txt")
	if err := os.WriteFile(file, []byte("x"), 0o644); err != nil {
		t.Fatal(err)
	}
	cases := []struct {
		name string
		ws   string
		hint string
	}{
		{"没有配", "", "设置页"},
		{"不存在", filepath.Join(t.TempDir(), "没有这个目录"), "不是目录"},
		{"指到文件", file, "不是目录"},
	}
	for _, c := range cases {
		t.Run(c.name, func(t *testing.T) {
			_, err := Deliver(DeliverRequest{Dir: f.Root, Workspace: c.ws})
			if !errors.Is(err, ErrNoWorkspaceDir) {
				t.Fatalf("err = %v，想要 ErrNoWorkspaceDir", err)
			}
			if !strings.Contains(err.Error(), c.hint) {
				t.Errorf("文案里应有 %q：%v", c.hint, err)
			}
		})
	}
}

// TestDeliver_NoPackage: 包里一件东西都没有时给 NOT_FOUND 类的错，不是 panic 或空交付。
func TestDeliver_NoPackage(t *testing.T) {
	f := newFixture(t)
	if err := os.Remove(f.Pkg); err != nil {
		t.Fatal(err)
	}
	if _, err := Deliver(DeliverRequest{Dir: f.Root, Workspace: t.TempDir()}); !errors.Is(err, ErrNoPackage) {
		t.Fatalf("err = %v，想要 ErrNoPackage", err)
	}
}
