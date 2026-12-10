package taskws

import (
	"errors"
	"os"
	"path/filepath"
	"strings"
	"testing"

	"github.com/luyaogod/TT/internal/devdata"
)

// 离线半边：GetStatus 不该查库，但要能从材料里的 .tap 读出 ver / type。
// fixture 的 .tap 根是 ver="1" type="M"（见 internal/dev/testutil.NormalTAP）。
func TestGetStatus_RevisionOfflineHalf(t *testing.T) {
	f := newFixture(t)
	st := f.status()

	if st.Revision == nil {
		t.Fatal("材料里有 .tap，Revision 不该是 nil")
	}
	if st.Revision.TapVer != 1 {
		t.Errorf("TapVer = %d，期望 1", st.Revision.TapVer)
	}
	if st.Revision.TapType != "M" {
		t.Errorf("TapType = %q，期望 M", st.Revision.TapType)
	}
	if st.Revision.Checked {
		t.Error("没加 --rev 时不该标成已核对")
	}
	if !strings.Contains(st.Revision.TapFile, ".tap") {
		t.Errorf("TapFile = %q，期望指向 .tap", st.Revision.TapFile)
	}
}

// 材料清单缺失时按约定路径 dzx/<prog>.tap 兜底。
func TestLocalTap_FallbackWhenNoManifest(t *testing.T) {
	dir := t.TempDir()
	p := filepath.Join(dir, "dzx", "axcq513.tap")
	if err := os.MkdirAll(filepath.Dir(p), 0o755); err != nil {
		t.Fatal(err)
	}
	body := `<add_points prog="axcq513" ver="7" type="Q" identity="c">` + "\n</add_points>\n"
	if err := os.WriteFile(p, []byte(body), 0o644); err != nil {
		t.Fatal(err)
	}
	loc, ok := LocalTap(dir, nil, "axcq513")
	if !ok || loc.Ver != 7 || loc.Type != "Q" {
		t.Fatalf("LocalTap = (%+v,%v)，期望 ver=7 type=Q ok", loc, ok)
	}
}

func TestLocalTap_Missing(t *testing.T) {
	if loc, ok := LocalTap(t.TempDir(), nil, "axcq513"); ok || loc.Rel != "" {
		t.Fatalf("空目录不该读出 .tap：%+v %v", loc, ok)
	}
	if _, ok := LocalTap("", nil, "axcq513"); ok {
		t.Fatal("空目录参数不该读出 .tap")
	}
}

func TestRevisionVerdict(t *testing.T) {
	cases := []struct {
		name       string
		tap, srv   int
		wantSubstr string
	}{
		{"一致", 3, 3, "一致"},
		{"落后一版", 2, 3, "少 1 版"},
		{"差很多", 1, 9, "不一致"},
		{"本地读不到", 0, 3, "无法比对"},
		{"服务器为 0", 3, 0, "无法比对"},
	}
	for _, c := range cases {
		got := revisionVerdict(c.tap, c.srv)
		if !strings.Contains(got, c.wantSubstr) {
			t.Errorf("%s：revisionVerdict(%d,%d) = %q，期望含 %q", c.name, c.tap, c.srv, got, c.wantSubstr)
		}
	}
	// "差 1" 必须点出错误码，否则用户不知道该往哪查。
	if got := revisionVerdict(2, 3); !strings.Contains(got, "adz-00152") {
		t.Errorf("签出未上传的提示没给错误码：%q", got)
	}
}

func TestAttachServerRevision(t *testing.T) {
	st := &Status{Revision: &RevisionStatus{TapVer: 2, TapType: "M"}}
	AttachServerRevision(st, &devdata.Revision{Identity: "c", Construct: 3, Spec: 3, Code: 3})
	r := st.Revision
	if !r.Checked || r.ServerIdentity != "c" || r.ServerConstruct != 3 || r.ServerSpec != 3 || r.ServerCode != 3 {
		t.Fatalf("服务器半边没填对：%+v", r)
	}
	if !strings.Contains(r.Verdict, "少 1 版") {
		t.Errorf("Verdict = %q，期望点明落后一版", r.Verdict)
	}

	// 一致
	st2 := &Status{Revision: &RevisionStatus{TapVer: 3}}
	AttachServerRevision(st2, &devdata.Revision{Identity: "c", Construct: 3, Code: 3})
	if !strings.Contains(st2.Revision.Verdict, "一致") {
		t.Errorf("Verdict = %q，期望一致", st2.Revision.Verdict)
	}

	// 查得到库但没有该程序的记录 → Checked=true（确实核过）、无 Verdict、写 Note
	st3 := &Status{}
	AttachServerRevision(st3, nil)
	if st3.Revision == nil {
		t.Fatal("rev=nil 也应建立 Revision 段")
	}
	if !st3.Revision.Checked {
		t.Error("确实核过了，Checked 应为 true")
	}
	if st3.Revision.Verdict != "" {
		t.Errorf("没有服务器版次时不该给结论，实得 %q", st3.Revision.Verdict)
	}
	if st3.Revision.Note == "" {
		t.Error("没有服务器版次时应写 Note 说明原因")
	}
}

func TestNoteRevisionError(t *testing.T) {
	st := &Status{}
	NoteRevisionError(st, errors.New("连不上库"))
	if st.Revision == nil || !strings.Contains(st.Revision.Note, "连不上库") {
		t.Fatalf("失败原因没记下来：%+v", st.Revision)
	}
	// nil 参数与 nil 错误都不该 panic
	NoteRevisionError(nil, errors.New("x"))
	NoteRevisionError(st, nil)
}
