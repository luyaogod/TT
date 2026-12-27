package web

import (
	"bytes"
	"encoding/json"
	"mime/multipart"
	"net/http"
	"net/http/httptest"
	"os"
	"path/filepath"
	"strings"
	"testing"
)

// 站点导出/导入的对内契约:文件名安全、单站/全部可往返、上传容错、坏文件不致命。
//
// 这些端点在默认档就能完整覆盖 —— 不需要真连一台服务器。

func TestSiteFileNameIsSafe(t *testing.T) {
	cases := []struct{ in, want string }{
		{"109tst", "109tst.json"},
		// 路径分隔符与 Windows 非法字符都要换掉:站点名是自由文本,直接拼进路径会写错位置。
		{"a/b:c*d?e\"f<g>h|i", "a_b_c_d_e_f_g_h_i.json"},
		{"  前后空格  ", "前后空格.json"},
		{"...hidden", "hidden.json"},
		// 全是分隔符时替换成下划线,仍是一个合法文件名(不必退化成 site.json)。
		{"///", "___.json"},
		{"", "site.json"},
	}
	for _, c := range cases {
		if got := siteFileName(c.in); got != c.want {
			t.Errorf("siteFileName(%q) = %q, want %q", c.in, got, c.want)
		}
	}
	// 过长名字要截断(Windows 的 MAX_PATH,而目录本身可能已经很深)。
	long := siteFileName(strings.Repeat("测", 200))
	if n := len([]rune(long)); n > 70 {
		t.Errorf("long name not truncated: %d runes", n)
	}
}

type uploadPart struct {
	name string
	body string
}

// doSiteUpload 按浏览器的真实形态提交 multipart/form-data:
// 文件放在 files 字段里,可多个,服务端只读上传的字节,不再扫描本机目录。
func doSiteUpload(t *testing.T, s *Server, files []uploadPart) (*httptest.ResponseRecorder, map[string]any) {
	t.Helper()
	var buf bytes.Buffer
	mw := multipart.NewWriter(&buf)
	for _, f := range files {
		part, err := mw.CreateFormFile("files", f.name)
		if err != nil {
			t.Fatal(err)
		}
		if _, err := part.Write([]byte(f.body)); err != nil {
			t.Fatal(err)
		}
	}
	if err := mw.Close(); err != nil {
		t.Fatal(err)
	}
	req := httptest.NewRequest(http.MethodPost, "/api/hosts/import", &buf)
	req.Header.Set("Content-Type", mw.FormDataContentType())
	req.RemoteAddr = "127.0.0.1:54321"
	rec := httptest.NewRecorder()
	s.Handler().ServeHTTP(rec, req)

	out := map[string]any{}
	_ = json.Unmarshal(rec.Body.Bytes(), &out)
	return rec, out
}

func TestHostsExportThenImportRoundTrip(t *testing.T) {
	s, _ := newTestServer(t, seededConfig)
	dir := t.TempDir()

	rec, body := doJSON(t, s, "POST", "/api/hosts/export", map[string]any{"name": "开发环境", "dir": dir})
	if rec.Code != 200 {
		t.Fatalf("export status = %d (body %v)", rec.Code, body)
	}
	path, _ := body["path"].(string)
	if filepath.Dir(path) != dir || !strings.HasSuffix(path, "开发环境.json") {
		t.Fatalf("export path = %q", path)
	}
	raw, err := os.ReadFile(path)
	if err != nil {
		t.Fatal(err)
	}
	var f siteFile
	if err := json.Unmarshal(raw, &f); err != nil {
		t.Fatalf("导出的文件不是 JSON: %v", err)
	}
	if f.Kind != siteFileKind || f.SchemaVersion != siteFileVersion {
		t.Fatalf("kind/version = %q/%d", f.Kind, f.SchemaVersion)
	}
	// 数据库连接必须一起带走:否则"导出再导入"会静默丢掉库配置。
	if f.Site.DB == nil || f.Site.DB.Host != "10.0.0.2" {
		t.Fatalf("site.db 没有随文件导出: %+v", f.Site.DB)
	}

	rec, body = doSiteUpload(t, s, []uploadPart{{name: filepath.Base(path), body: string(raw)}})
	if rec.Code != 200 {
		t.Fatalf("import status = %d (body %v)", rec.Code, body)
	}
	sites, _ := body["sites"].([]any)
	if len(sites) != 1 {
		t.Fatalf("sites = %v", body["sites"])
	}
	got, _ := sites[0].(map[string]any)
	if got["id"] == "" || got["file"] != "开发环境.json" {
		t.Fatalf("imported item identity = %v", got)
	}
	site, _ := got["site"].(map[string]any)
	if site["name"] != "开发环境" || site["host"] != "10.0.0.1" || site["port"] != float64(22) {
		t.Fatalf("imported site = %v", site)
	}
}

const twoSitesConfig = `{
  "schemaVersion": 4,
  "hosts": {
    "sshs": [
      {"name":"甲环境","host":"10.0.0.1","port":22,"user":"u","password":"p",
       "db":{"type":"oracle","host":"10.0.0.2","port":1521,"service":"t100dev"}},
      {"name":"乙环境","host":"10.1.0.1","port":2200,"user":"v","password":"q"}
    ]
  }
}`

func TestHostsExportAllThenImportRoundTrip(t *testing.T) {
	s, _ := newTestServer(t, twoSitesConfig)
	dir := t.TempDir()

	rec, body := doJSON(t, s, "POST", "/api/hosts/export", map[string]any{"all": true, "dir": dir})
	if rec.Code != 200 {
		t.Fatalf("export all status = %d (body %v)", rec.Code, body)
	}
	if body["count"] != float64(2) {
		t.Fatalf("exported count = %v, want 2", body["count"])
	}
	path, _ := body["path"].(string)
	if filepath.Dir(path) != dir || filepath.Base(path) != siteAllFileName {
		t.Fatalf("export all path = %q", path)
	}
	raw, err := os.ReadFile(path)
	if err != nil {
		t.Fatal(err)
	}
	var f siteBundle
	if err := json.Unmarshal(raw, &f); err != nil {
		t.Fatalf("全部导出的文件不是 JSON: %v", err)
	}
	if f.Kind != siteBundleKind || f.SchemaVersion != siteFileVersion || len(f.Sites) != 2 {
		t.Fatalf("bundle kind/version/sites = %q/%d/%d", f.Kind, f.SchemaVersion, len(f.Sites))
	}
	if f.Sites[0].Name != "甲环境" || f.Sites[0].DB == nil || f.Sites[0].DB.Host != "10.0.0.2" {
		t.Fatalf("第一个站点没有完整导出: %+v", f.Sites[0])
	}
	if f.Sites[1].Name != "乙环境" || f.Sites[1].Port != 2200 {
		t.Fatalf("第二个站点没有完整导出: %+v", f.Sites[1])
	}

	rec, body = doSiteUpload(t, s, []uploadPart{{name: filepath.Base(path), body: string(raw)}})
	if rec.Code != 200 {
		t.Fatalf("import all status = %d (body %v)", rec.Code, body)
	}
	sites, _ := body["sites"].([]any)
	if len(sites) != 2 {
		t.Fatalf("imported items = %v, want 2", body["sites"])
	}
	for i, want := range []string{"甲环境", "乙环境"} {
		item, _ := sites[i].(map[string]any)
		site, _ := item["site"].(map[string]any)
		if site["name"] != want {
			t.Errorf("item %d name = %v, want %q", i, site["name"], want)
		}
		if item["file"] != siteAllFileName {
			t.Errorf("item %d file = %v", i, item["file"])
		}
		// 同一个文件里有多个站点,前端要靠响应里的唯一 ID 区分勾选行。
		if item["id"] == "" || item["id"] == sites[(i+1)%2].(map[string]any)["id"] {
			t.Errorf("item %d has no unique id: %v", i, item["id"])
		}
	}
}

func TestHostsImportToleratesBadFilesAndBareSites(t *testing.T) {
	s, _ := newTestServer(t, seededConfig)
	rec, body := doSiteUpload(t, s, []uploadPart{
		// 1) 一个不是站点的 json
		{name: "noise.json", body: `{"hello":"world"}`},
		// 2) 手写的裸站点对象(不套 kind/site 外壳)—— 刻意留的口子
		{name: "bare.json", body: `{"name":"手写站点","host":"10.9.9.9","user":"u","password":"p"}`},
		// 3) 非 JSON 文件要给出明确原因,而不是静默丢掉
		{name: "readme.txt", body: "x"},
		// 4) 坏 JSON
		{name: "broken.json", body: `{"name":`},
	})
	if rec.Code != 200 {
		t.Fatalf("status = %d (body %v)", rec.Code, body)
	}
	sites, _ := body["sites"].([]any)
	if len(sites) != 4 {
		t.Fatalf("sites = %v, want 4", body["sites"])
	}
	var okCount, errCount int
	for _, it := range sites {
		m, _ := it.(map[string]any)
		if m["error"] != nil {
			errCount++
			continue
		}
		okCount++
		site, _ := m["site"].(map[string]any)
		if site["name"] != "手写站点" {
			t.Errorf("bare site = %v", site)
		}
		// 端口缺省要补成 22,否则导进来的环境是个连不上的 "host:0"。
		if site["port"] != float64(22) {
			t.Errorf("port = %v, want 22", site["port"])
		}
	}
	if okCount != 1 || errCount != 3 {
		t.Fatalf("ok=%d err=%d, want 1/3", okCount, errCount)
	}
}

func TestHostsImportBundlePartiallyValid(t *testing.T) {
	s, _ := newTestServer(t, seededConfig)
	bundle := `{
	  "kind":"tt-sites","schemaVersion":1,"sites":[
	    {"name":"可导入","host":"10.8.0.1","user":"u"},
	    {"name":"缺地址","user":"u"}
	  ]
	}`
	rec, body := doSiteUpload(t, s, []uploadPart{{name: "all.json", body: bundle}})
	if rec.Code != 200 {
		t.Fatalf("status = %d (body %v)", rec.Code, body)
	}
	sites, _ := body["sites"].([]any)
	if len(sites) != 2 {
		t.Fatalf("sites = %v, want 2", body["sites"])
	}
	first, _ := sites[0].(map[string]any)
	second, _ := sites[1].(map[string]any)
	if first["site"] == nil || second["error"] == nil {
		t.Fatalf("有效站点应保留、坏站点应单独报错: %v", sites)
	}
	if !strings.Contains(second["error"].(string), "host") {
		t.Fatalf("bad item error = %v", second["error"])
	}
}

func TestHostsImportRejectsEmptyOversizeAndDirectoryRequests(t *testing.T) {
	s, _ := newTestServer(t, seededConfig)
	dir := t.TempDir()

	// 旧接口的 {dir} 请求不能再触发目录扫描:导入只接收上传的文件。
	rec, body := doJSON(t, s, "POST", "/api/hosts/import", map[string]any{"dir": dir})
	if rec.Code != 400 {
		t.Fatalf("dir import status = %d, want 400 (body %v)", rec.Code, body)
	}
	rec, body = doSiteUpload(t, s, nil)
	if rec.Code != 400 {
		t.Fatalf("no files status = %d, want 400 (body %v)", rec.Code, body)
	}
	rec, body = doSiteUpload(t, s, []uploadPart{{name: "huge.json", body: strings.Repeat("x", siteFileMaxBytes+1)}})
	if rec.Code != 200 {
		t.Fatalf("oversize file status = %d (body %v)", rec.Code, body)
	}
	sites, _ := body["sites"].([]any)
	if len(sites) != 1 {
		t.Fatalf("oversize sites = %v", body["sites"])
	}
	if msg, _ := sites[0].(map[string]any)["error"].(string); !strings.Contains(msg, "太大") {
		t.Fatalf("oversize error = %q", msg)
	}

	// 整包超过请求上限:拒绝这一次上传,不能把几十 MB 都吞进内存。
	rec, body = doSiteUpload(t, s, []uploadPart{{name: "huge.json", body: strings.Repeat("x", siteImportMaxBodyBytes+1)}})
	if rec.Code != 413 {
		t.Fatalf("oversize request status = %d, want 413 (body %v)", rec.Code, body)
	}
}

func TestHostsExportRejectsUnknownNameAndBadDir(t *testing.T) {
	s, _ := newTestServer(t, seededConfig)
	dir := t.TempDir()

	rec, body := doJSON(t, s, "POST", "/api/hosts/export", map[string]any{"name": "不存在", "dir": dir})
	if rec.Code != 404 {
		t.Fatalf("status = %d, want 404 (body %v)", rec.Code, body)
	}
	rec, body = doJSON(t, s, "POST", "/api/hosts/export", map[string]any{"name": "开发环境", "dir": ""})
	if rec.Code != 400 {
		t.Fatalf("empty dir status = %d, want 400 (body %v)", rec.Code, body)
	}
	rec, body = doJSON(t, s, "POST", "/api/hosts/export", map[string]any{"all": true, "dir": ""})
	if rec.Code != 400 {
		t.Fatalf("export all empty dir status = %d, want 400 (body %v)", rec.Code, body)
	}
}

func TestHostsExportAllRejectsEmptyList(t *testing.T) {
	s, _ := newTestServer(t, `{"schemaVersion":4,"hosts":{"sshs":[]}}`)
	rec, body := doJSON(t, s, "POST", "/api/hosts/export", map[string]any{"all": true, "dir": t.TempDir()})
	if rec.Code != 400 {
		t.Fatalf("export all empty list status = %d, want 400 (body %v)", rec.Code, body)
	}
}
