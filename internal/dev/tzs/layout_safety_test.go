package tzs

import (
	"encoding/xml"
	"os"
	"path/filepath"
	"strconv"
	"strings"
	"testing"
)

// These regressions run against a private copy of the pinned tzs-mini workspace. They exercise
// the designer-backed engine through --stdio, then inspect both the reopened model and the saved
// .4fd. That saved/reopened check is deliberate: before this fix, move returned a correct
// in-memory order while the serialized Table child order and derived coordinates were stale.

type layoutFinding struct {
	Code    string `json:"code"`
	Path    string `json:"path"`
	Name    string `json:"name"`
	Message string `json:"message"`
}

type layoutCheckReply struct {
	Clean        bool            `json:"clean"`
	Errors       []layoutFinding `json:"errors"`
	Warnings     []layoutFinding `json:"warnings"`
	ErrorCount   int             `json:"errorCount"`
	WarningCount int             `json:"warningCount"`
	TableCount   int             `json:"tableCount"`
	ColumnCount  int             `json:"columnCount"`
	ReadOnly     bool            `json:"readOnly"`
}

type tableWarning struct {
	Code          string `json:"code"`
	Message       string `json:"message"`
	SuggestedVerb string `json:"suggestedVerb"`
}

type appendTableReply struct {
	Path         string   `json:"path"`
	ContainerTag string   `json:"containerTag"`
	Table        string   `json:"table"`
	Columns      []string `json:"columns"`
	Count        int      `json:"count"`
	Added        []struct {
		Path   string `json:"path"`
		Name   string `json:"name"`
		Tag    string `json:"tag"`
		Table  string `json:"table"`
		Column string `json:"column"`
		Index  int    `json:"index"`
	} `json:"added"`
}

type moveReply struct {
	Path    string `json:"path"`
	Name    string `json:"name"`
	From    int    `json:"from"`
	To      int    `json:"to"`
	Changed bool   `json:"changed"`
	Noop    bool   `json:"noop"`
}

type fieldAddReply struct {
	Warnings []tableWarning `json:"warnings"`
}

type layoutAttrReply struct {
	Applied  bool           `json:"applied"`
	Warnings []tableWarning `json:"warnings"`
}

type reparentReply struct {
	Count int `json:"count"`
	Moved []struct {
		Path string `json:"path"`
		Name string `json:"name"`
		Tag  string `json:"tag"`
	} `json:"moved"`
}

func safetyMiniCopy(t *testing.T) (string, string) {
	t.Helper()
	env := requireMiniCorpus(t)
	ws := filepath.Join(t.TempDir(), "ws")
	copySafetyTree(t, env.root, ws)
	return env.exe, ws
}

func copySafetyTree(t *testing.T, src, dst string) {
	t.Helper()
	err := filepath.Walk(src, func(p string, info os.FileInfo, err error) error {
		if err != nil {
			return err
		}
		rel, err := filepath.Rel(src, p)
		if err != nil {
			return err
		}
		out := filepath.Join(dst, rel)
		if info.IsDir() {
			return os.MkdirAll(out, 0o755)
		}
		b, err := os.ReadFile(p)
		if err != nil {
			return err
		}
		return os.WriteFile(out, b, info.Mode().Perm())
	})
	if err != nil {
		t.Fatalf("拷贝最小语料到临时工作区失败: %v", err)
	}
}

func safetyOpen(t *testing.T, s *stdioSession, label, pkg string) string {
	t.Helper()
	r, ok := ask[openReply](t, s, label+" open", "open", map[string]any{"path": pkg})
	if !ok || r.Handle == "" {
		t.Fatalf("%s: 没拿到 handle", label)
	}
	return r.Handle
}

func safetyClose(t *testing.T, s *stdioSession, label, handle string) {
	t.Helper()
	r, err := s.call("close", map[string]any{"handle": handle})
	if err != nil || r == nil || !r.OK {
		t.Fatalf("%s: close 失败: reply=%+v err=%v", label, r, err)
	}
}

func safetyFind(root *treeNode, pred func(*treeNode) bool) *treeNode {
	var all []*treeNode
	walkTree(root, &all)
	for _, n := range all {
		if pred(n) {
			return n
		}
	}
	return nil
}

func safetyFindNamed(root *treeNode, name string) *treeNode {
	return safetyFind(root, func(n *treeNode) bool { return n.Name == name })
}

func safetyNames(nodes []*treeNode) []string {
	out := make([]string, 0, len(nodes))
	for _, n := range nodes {
		out = append(out, n.Name)
	}
	return out
}

func safetyEqualStrings(a, b []string) bool {
	if len(a) != len(b) {
		return false
	}
	for i := range a {
		if a[i] != b[i] {
			return false
		}
	}
	return true
}

func safetyLayoutCheck(t *testing.T, s *stdioSession, label, h string) layoutCheckReply {
	t.Helper()
	r, ok := ask[layoutCheckReply](t, s, label+" layout_check", "layout_check", map[string]any{"handle": h})
	if !ok {
		t.Fatalf("%s: layout_check 没有成功应答", label)
	}
	if r.ErrorCount != len(r.Errors) || r.WarningCount != len(r.Warnings) {
		t.Fatalf("%s: layout_check 计数与列表不一致: %+v", label, r)
	}
	return r
}

func safetyFindWarning(ws []tableWarning, code string) *tableWarning {
	for i := range ws {
		if ws[i].Code == code {
			return &ws[i]
		}
	}
	return nil
}

func safetyFindFinding(fs []layoutFinding, code, pathSuffix string) bool {
	for _, f := range fs {
		if f.Code == code && strings.HasSuffix(f.Path, pathSuffix) {
			return true
		}
	}
	return false
}

// fdNode is the small XML tree we need from a saved .4fd. Attributes and direct children are
// enough to assert the actual persisted Table layout without reimplementing any layout rule.
type fdNode struct {
	XMLName xml.Name
	Attrs   []xml.Attr `xml:",any,attr"`
	Kids    []fdNode   `xml:",any"`
}

func (n *fdNode) attr(name string) string {
	for _, a := range n.Attrs {
		if a.Name.Local == name {
			return a.Value
		}
	}
	return ""
}

func (n *fdNode) find(pred func(*fdNode) bool) *fdNode {
	if pred(n) {
		return n
	}
	for i := range n.Kids {
		if got := n.Kids[i].find(pred); got != nil {
			return got
		}
	}
	return nil
}

func safetySavedTable(t *testing.T, saved, tableName string) *fdNode {
	t.Helper()
	text, err := zipEntryText(saved, ".4fd")
	if err != nil {
		t.Fatalf("读取保存包的 .4fd 失败: %v", err)
	}
	var root fdNode
	if err := xml.Unmarshal([]byte(strings.TrimPrefix(text, "\uFEFF")), &root); err != nil {
		t.Fatalf("解析保存包的 .4fd 失败: %v", err)
	}
	table := root.find(func(n *fdNode) bool {
		return n.XMLName.Local == "Table" && n.attr("name") == tableName
	})
	if table == nil {
		t.Fatalf("保存包的 .4fd 里找不到 Table %s", tableName)
	}
	return table
}

func safetyFDNames(table *fdNode) []string {
	out := make([]string, 0, len(table.Kids))
	for i := range table.Kids {
		out = append(out, table.Kids[i].attr("name"))
	}
	return out
}

// safetyAssertTableCoordinates is the same invariant layout_check reports: every Table column's
// posX is the cumulative width of its preceding columns, and Table columns use posY=0.
func safetyAssertTableCoordinates(t *testing.T, label string, table *fdNode) {
	t.Helper()
	expected := 0
	for i := range table.Kids {
		c := &table.Kids[i]
		name := c.attr("name")
		if got := c.attr("posX"); got != strconv.Itoa(expected) {
			t.Errorf("%s: %s posX=%q，按列序与宽度应为 %d", label, name, got, expected)
		}
		if got := c.attr("posY"); got != "0" {
			t.Errorf("%s: %s posY=%q，标准 Table 列应为 0", label, name, got)
		}
		width, err := strconv.Atoi(c.attr("gridWidth"))
		if err != nil || width <= 0 {
			t.Errorf("%s: %s gridWidth=%q 不是有效宽度", label, name, c.attr("gridWidth"))
			return
		}
		expected += width
	}
}

func TestAppendTableFieldsAtomicAndPersisted(t *testing.T) {
	exe, ws := safetyMiniCopy(t)
	s := startStdio(t, exe, ws, perFileBudget)
	defer s.close()
	h := safetyOpen(t, s, "append", filepath.Join(ws, "aapp320(c).tzs"))

	root := formTree(t, s, "append", h)
	table := safetyFindNamed(root, "s_detail1")
	if table == nil || table.Tag != "Table" {
		t.Fatalf("aapp320 夹具里找不到 Table s_detail1")
	}
	oldNames := safetyNames(table.Children)
	before := safetyLayoutCheck(t, s, "append pristine", h)
	if !before.Clean || before.ErrorCount != 0 || before.WarningCount != 0 {
		t.Fatalf("pristine aapp320 应通过本 lint：%+v", before)
	}

	got, ok := ask[appendTableReply](t, s, "append two columns", "append_table_fields", map[string]any{
		"handle": h, "path": table.Path, "table": "pmdo_t", "columns": []string{"pmdo008", "pmdo009"},
	})
	if !ok {
		return
	}
	if got.Count != 2 || len(got.Added) != 2 || got.ContainerTag != "Table" || got.Table != "pmdo_t" {
		t.Fatalf("append_table_fields 返回形状不对: %+v", got)
	}
	if !safetyEqualStrings(got.Columns, []string{"pmdo008", "pmdo009"}) {
		t.Fatalf("append columns 应为 [pmdo008 pmdo009]，得 %v", got.Columns)
	}
	for _, a := range got.Added {
		if a.Tag == "Label" {
			t.Errorf("append_table_fields 不应产出 Label 列: %+v", a)
		}
		if a.Table != "pmdo_t" || (a.Column != "pmdo008" && a.Column != "pmdo009") {
			t.Errorf("新列未绑定到指定表/列: %+v", a)
		}
	}

	root = formTree(t, s, "append after", h)
	table = safetyFindNamed(root, "s_detail1")
	if len(table.Children) != len(oldNames)+2 {
		t.Fatalf("Table 列数应从 %d 变 %d，实得 %d", len(oldNames), len(oldNames)+2, len(table.Children))
	}
	if !safetyEqualStrings(safetyNames(table.Children)[:len(oldNames)], oldNames) {
		t.Errorf("append 不应改动已有列及顺序")
	}
	if !safetyEqualStrings(safetyNames(table.Children)[len(oldNames):], []string{got.Added[0].Name, got.Added[1].Name}) {
		t.Errorf("新列应按请求顺序追加到末尾，实得 %v", safetyNames(table.Children)[len(oldNames):])
	}
	for _, c := range table.Children {
		if c.Tag == "Label" {
			t.Errorf("append 后 Table 里出现直接 Label 列 %s", c.Name)
		}
	}

	lc := safetyLayoutCheck(t, s, "append after", h)
	if !lc.Clean || lc.ColumnCount != len(oldNames)+2 {
		t.Fatalf("append 后 layout_check 应干净且列数 %d: %+v", len(oldNames)+2, lc)
	}

	out := filepath.Join(ws, "_tdev_safety_append.tzs")
	if _, ok := ask[saveReply](t, s, "append save", "save", map[string]any{"handle": h, "out": out}); !ok {
		return
	}
	saved := safetySavedTable(t, out, "s_detail1")
	if !safetyEqualStrings(safetyFDNames(saved), safetyNames(table.Children)) {
		t.Errorf("保存的 .4fd 列顺序与模型不一致:\n  saved=%v\n  model=%v",
			safetyFDNames(saved), safetyNames(table.Children))
	}
	for i := range saved.Kids {
		if saved.Kids[i].XMLName.Local == "Label" {
			t.Errorf("保存的 .4fd 里 Table 仍直接含 Label: %s", saved.Kids[i].attr("name"))
		}
	}
	safetyAssertTableCoordinates(t, "append save", saved)

	safetyClose(t, s, "append", h)
	h2 := safetyOpen(t, s, "append reopen", out)
	lc = safetyLayoutCheck(t, s, "append reopen", h2)
	if !lc.Clean {
		t.Errorf("重开保存包后 layout_check 不清爽: %+v", lc)
	}

	// The verb is deliberately Table-only. A non-Table target must be refused before any change.
	badTarget := safetyFindNamed(root, "mainlayout")
	reply, err := s.call("append_table_fields", map[string]any{
		"handle": h2, "path": badTarget.Path, "table": "pmdo_t", "columns": []string{"pmdo001"},
	})
	if err != nil {
		t.Fatalf("append on non-Table transport: %v", err)
	}
	if reply == nil || reply.OK || reply.Error == nil || reply.Error.Code != "E_BAD_PARAM" {
		t.Errorf("append 非 Table 应回 E_BAD_PARAM，得 %+v", reply)
	}
}

func TestMovePersistsOrderAndDerivedCoordinates(t *testing.T) {
	exe, ws := safetyMiniCopy(t)
	s := startStdio(t, exe, ws, perFileBudget)
	defer s.close()
	h := safetyOpen(t, s, "move", filepath.Join(ws, "aapp320(c).tzs"))

	root := formTree(t, s, "move", h)
	table := safetyFindNamed(root, "s_detail1")
	if table == nil || len(table.Children) < 3 {
		t.Fatalf("aapp320 s_detail1 列数不足: %+v", table)
	}
	oldNames := safetyNames(table.Children)
	moved := table.Children[0]
	last := table.Children[len(table.Children)-1]

	mv, ok := ask[moveReply](t, s, "move first to last", "move", map[string]any{
		"handle": h, "path": moved.Path, "to": "last",
	})
	if !ok {
		return
	}
	if !mv.Changed || mv.From != 0 || mv.To != len(oldNames)-1 {
		t.Fatalf("move first→last 返回不对: %+v", mv)
	}

	root = formTree(t, s, "move after", h)
	table = safetyFindNamed(root, "s_detail1")
	after := safetyNames(table.Children)
	want := append([]string{}, oldNames[1:]...)
	want = append(want, moved.Name)
	if !safetyEqualStrings(after, want) {
		t.Fatalf("内存列序不对:\n  want=%v\n  got =%v", want, after)
	}
	if table.Children[len(table.Children)-1].Name != moved.Name {
		t.Errorf("move to=last 后模型最后一列不是 %s", moved.Name)
	}
	lc := safetyLayoutCheck(t, s, "move after", h)
	if !lc.Clean {
		t.Fatalf("move 后应在内存/文本两侧都同步，layout_check 报: errors=%+v warnings=%+v", lc.Errors, lc.Warnings)
	}

	out := filepath.Join(ws, "_tdev_safety_move.tzs")
	if _, ok := ask[saveReply](t, s, "move save", "save", map[string]any{"handle": h, "out": out}); !ok {
		return
	}
	saved := safetySavedTable(t, out, "s_detail1")
	if !safetyEqualStrings(safetyFDNames(saved), after) {
		t.Fatalf("保存 .4fd 列序与内存模型漂移:\n  saved=%v\n  model=%v", safetyFDNames(saved), after)
	}
	if got := saved.Kids[len(saved.Kids)-1].attr("name"); got != moved.Name {
		t.Errorf("保存 .4fd 最后一列应为 %s，实得 %s（旧最后列是 %s）", moved.Name, got, last.Name)
	}
	safetyAssertTableCoordinates(t, "move save", saved)

	safetyClose(t, s, "move", h)
	h2 := safetyOpen(t, s, "move reopen", out)
	lc = safetyLayoutCheck(t, s, "move reopen", h2)
	if !lc.Clean {
		t.Errorf("重开 move 产出后 layout_check 报: errors=%+v warnings=%+v", lc.Errors, lc.Warnings)
	}
	root = formTree(t, s, "move reopen", h2)
	if got := safetyNames(safetyFindNamed(root, "s_detail1").Children); !safetyEqualStrings(got, after) {
		t.Errorf("重开后的列序仍不稳定:\n  want=%v\n  got =%v", after, got)
	}

	// No-op move must not rebuild the text / rewrite coordinates.
	noop, ok := ask[moveReply](t, s, "move last to last", "move", map[string]any{
		"handle": h2, "path": table.Children[len(table.Children)-1].Path, "to": "last",
	})
	if ok && (noop.Changed || !noop.Noop) {
		t.Errorf("已在最后的元素再 move to=last 应为 noop: %+v", noop)
	}
}

func TestReparentSynchronizesBothContainers(t *testing.T) {
	exe, ws := safetyMiniCopy(t)
	s := startStdio(t, exe, ws, perFileBudget)
	defer s.close()
	h := safetyOpen(t, s, "reparent", filepath.Join(ws, "aapp320(c).tzs"))

	root := formTree(t, s, "reparent", h)
	table := safetyFindNamed(root, "s_detail1")
	grid := safetyFindNamed(root, "grid_8")
	if table == nil || grid == nil {
		t.Fatalf("夹具里找不到 s_detail1 或 grid_8")
	}
	var moved *treeNode
	for _, c := range table.Children {
		if c.Name == "check" {
			moved = c
			break
		}
	}
	if moved == nil {
		t.Fatalf("s_detail1 里找不到 check 列")
	}
	rep, ok := ask[reparentReply](t, s, "reparent check", "reparent", map[string]any{
		"handle": h, "paths": []string{moved.Path}, "into": grid.Path,
	})
	if !ok || rep.Count != 1 || len(rep.Moved) != 1 {
		return
	}

	root = formTree(t, s, "reparent after", h)
	table = safetyFindNamed(root, "s_detail1")
	grid = safetyFindNamed(root, "grid_8")
	if safetyFindNamed(table, "check") != nil {
		t.Errorf("reparent 后源 Table 仍有 check 列")
	}
	if safetyFindNamed(grid, "check") == nil {
		t.Errorf("reparent 后目标 grid_8 里没有 check")
	}
	lc := safetyLayoutCheck(t, s, "reparent after", h)
	if !lc.Clean {
		t.Fatalf("reparent 后两侧应同步，layout_check 报: errors=%+v warnings=%+v", lc.Errors, lc.Warnings)
	}

	out := filepath.Join(ws, "_tdev_safety_reparent.tzs")
	if _, ok := ask[saveReply](t, s, "reparent save", "save", map[string]any{"handle": h, "out": out}); !ok {
		return
	}
	saved := safetySavedTable(t, out, "s_detail1")
	for _, n := range safetyFDNames(saved) {
		if n == "check" {
			t.Errorf("保存 .4fd 的源 Table 仍含 check")
		}
	}
	safetyAssertTableCoordinates(t, "reparent save", saved)

	safetyClose(t, s, "reparent", h)
	h2 := safetyOpen(t, s, "reparent reopen", out)
	lc = safetyLayoutCheck(t, s, "reparent reopen", h2)
	if !lc.Clean {
		t.Errorf("重开 reparent 产出后 layout_check 报: errors=%+v warnings=%+v", lc.Errors, lc.Warnings)
	}
}

func TestLegacyFieldAddAndPosXWarnings(t *testing.T) {
	exe, ws := safetyMiniCopy(t)
	s := startStdio(t, exe, ws, perFileBudget)
	defer s.close()
	h := safetyOpen(t, s, "legacy", filepath.Join(ws, "aapp320(c).tzs"))

	if v := validate(t, s, "legacy baseline", h); v == nil {
		return
	}
	root := formTree(t, s, "legacy", h)
	table := safetyFindNamed(root, "s_detail1")
	if table == nil {
		t.Fatalf("夹具里找不到 s_detail1")
	}
	colPath := ""
	for _, c := range table.Children {
		if c.Name == "b_pmdsdocno" {
			colPath = c.Path
			break
		}
	}
	if colPath == "" {
		t.Fatalf("s_detail1 里找不到 b_pmdsdocno")
	}

	added, ok := ask[fieldAddReply](t, s, "legacy field_add", "field_add", map[string]any{
		"handle": h, "into": table.Path, "table": "pmdo_t", "columns": []string{"pmdo010"},
	})
	if !ok {
		return
	}
	if w := safetyFindWarning(added.Warnings, "TABLE_LABEL_PAIR"); w == nil || w.SuggestedVerb != "append_table_fields" {
		t.Errorf("field_add 向已有 Table 默认加字段应提示 TABLE_LABEL_PAIR + append_table_fields，得 %+v", added.Warnings)
	}

	root = formTree(t, s, "legacy after field_add", h)
	table = safetyFindNamed(root, "s_detail1")
	labelCount := 0
	for _, c := range table.Children {
		if c.Tag == "Label" {
			labelCount++
		}
	}
	if labelCount != 1 {
		t.Fatalf("旧 field_add 的默认行为应生成一个 Label 列供告警/诊断验证，实得 %d", labelCount)
	}
	lc := safetyLayoutCheck(t, s, "legacy after field_add", h)
	if lc.Clean || lc.ErrorCount == 0 {
		t.Fatalf("layout_check 应发现 Label 列: %+v", lc)
	}
	if !safetyFindFinding(lc.Errors, "LABEL_COLUMN", "/s_detail1/lbl_pmdo010") {
		t.Errorf("layout_check 没有报 LABEL_COLUMN 指向新 Label: %+v", lc.Errors)
	}
	for _, f := range lc.Errors {
		if strings.HasPrefix(f.Code, "MODEL_TEXT_") {
			t.Errorf("field_add 已同步模型→文本，不应再有 %s: %+v", f.Code, f)
		}
	}
	if v := validate(t, s, "legacy validate after field_add", h); v == nil {
		return
	} else if len(v.NewErrors) != 0 || len(v.NewWarnings) != 0 {
		t.Errorf("这是原生的已知边界（不查布局），本次不该改变 validate 的口径: %+v %+v", v.NewErrors, v.NewWarnings)
	}

	// Raw posX write still succeeds (kept-compatible), but the result must say it is derived and
	// that move is the operation for column order; the read-only lint reports the drift.
	attr, ok := ask[layoutAttrReply](t, s, "legacy set posX", "set_layout_attr", map[string]any{
		"handle": h, "path": colPath, "attr": "posX", "value": "777",
	})
	if !ok {
		return
	}
	if w := safetyFindWarning(attr.Warnings, "LAYOUT_DERIVED_POSITION"); w == nil || w.SuggestedVerb != "move" {
		t.Errorf("给 Table 列写 posX 应返回 LAYOUT_DERIVED_POSITION + move，得 %+v", attr.Warnings)
	}
	lc = safetyLayoutCheck(t, s, "legacy after posX", h)
	if !safetyFindFinding(lc.Warnings, "COLUMN_X_DRIFT", "/s_detail1/b_pmdsdocno") {
		t.Errorf("layout_check 应报告被 posX 写坏的列: %+v", lc.Warnings)
	}

	// container=Table is still accepted by field_add for compatibility, but the response now tells
	// the caller it created a NEW nested container rather than appending columns to this Table.
	nested, ok := ask[fieldAddReply](t, s, "legacy container=Table", "field_add", map[string]any{
		"handle": h, "into": table.Path, "table": "pmdo_t", "columns": []string{"pmdo011"}, "container": "Table",
	})
	if ok {
		if w := safetyFindWarning(nested.Warnings, "TABLE_CONTAINER_MODE"); w == nil || w.SuggestedVerb != "append_table_fields" {
			t.Errorf("field_add container=Table 应提示 TABLE_CONTAINER_MODE + append_table_fields，得 %+v", nested.Warnings)
		}
	}
}
