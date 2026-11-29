package web

import (
	"net/http"
	"net/http/httptest"
	"os"
	"path/filepath"
	"strings"
	"testing"
)

// 这一组用例**都停在弹窗之前**（守卫 / 参数校验 / 忙）。
//
// 任何一条真的走到 pickOnce，就会在跑测试这台机器上弹出系统对话框 —— 于是
// `go test` 会挂在等用户点按钮上。别把"正常选一个文件"写成用例：那条路要真机点。

// localPick POST /api/fs/pick 的"本机请求"基准，个别用例再改 RemoteAddr/Host。
func localPick(body string) *http.Request {
	r := httptest.NewRequest("POST", "/api/fs/pick", strings.NewReader(body))
	r.RemoteAddr = "127.0.0.1:5886"
	r.Host = "127.0.0.1:5886"
	return r
}

// TestFsPickRejectsNonLocal 钉住守卫：不是本机来的请求一律 403，绝不弹框。
//
// DNS rebinding 那条尤其要保：RemoteAddr 是回环、Host 是攻击者域名时，
// 浏览器会把响应算在攻击者域名名下 —— 只查 RemoteAddr 挡不住。
func TestFsPickRejectsNonLocal(t *testing.T) {
	cases := []struct {
		name         string
		remote, host string
	}{
		{"局域网", "10.0.0.5:5886", "10.0.0.5:5886"},
		{"DNS rebinding", "127.0.0.1:5886", "evil.com"},
	}
	for _, c := range cases {
		t.Run(c.name, func(t *testing.T) {
			r := localPick(`{}`)
			r.RemoteAddr = c.remote
			r.Host = c.host
			rec := httptest.NewRecorder()
			(&Server{}).hFsPick(rec, r)
			if rec.Code != http.StatusForbidden {
				t.Fatalf("code = %d, want 403（body=%s）", rec.Code, rec.Body.String())
			}
		})
	}
}

// TestFsPickRejectsInvalid 参数错了就在弹窗之前回 400，不要先弹框再报错。
func TestFsPickRejectsInvalid(t *testing.T) {
	tooMany := `{"exts":["a","b","c","d","e","f","g","h","i","j","k","l","m"]}`
	cases := []struct {
		name, body string
	}{
		{"多选+保存", `{"multi":true,"save":true}`},
		{"扩展名超限", tooMany},
		{"不是 JSON", `save`},
		{"空请求体", ``},
	}
	for _, c := range cases {
		t.Run(c.name, func(t *testing.T) {
			rec := httptest.NewRecorder()
			(&Server{}).hFsPick(rec, localPick(c.body))
			if rec.Code != http.StatusBadRequest {
				t.Fatalf("code = %d, want 400（body=%s）", rec.Code, rec.Body.String())
			}
		})
	}
}

// TestFsPickBusy 已经有对话框开着时，第二个请求 409 而不是再弹一个。
func TestFsPickBusy(t *testing.T) {
	pickMu.Lock()
	defer pickMu.Unlock()

	rec := httptest.NewRecorder()
	(&Server{}).hFsPick(rec, localPick(`{}`))
	if rec.Code != http.StatusConflict {
		t.Fatalf("code = %d, want 409（body=%s）", rec.Code, rec.Body.String())
	}
}

// TestPickFilters 扩展名归一：带不带点、"*."、大小写、非法字符、超长都要收得住。
func TestPickFilters(t *testing.T) {
	if got := pickFilters(nil); got != nil {
		t.Fatalf("没有扩展名时不该加筛选，got %v", got)
	}
	if got := pickFilters([]string{"", "  ", "a b", "too-long-extension-name"}); got != nil {
		t.Fatalf("全是不合法的扩展名时不该加筛选，got %v", got)
	}
	got := pickFilters([]string{"*.DOCX", "xlsx", ".csv", "xlsx"})
	if len(got) != 2 {
		t.Fatalf("应当是 2 条筛选器（可选文件 + 所有文件），got %d：%v", len(got), got)
	}
	want := []string{"*.docx", "*.xlsx", "*.csv", "*.xlsx"}
	if strings.Join(got[0].Patterns, ",") != strings.Join(want, ",") {
		t.Errorf("patterns = %v, want %v", got[0].Patterns, want)
	}
	if len(got[1].Patterns) != 1 || got[1].Patterns[0] != "*" {
		t.Errorf(`最后一条应当是"所有文件"兜底，got %v`, got[1])
	}
}

// TestPickInitial 初值归一：存在的目录原样、不存在的文件名留给保存框预填、
// 父目录都不存在时上溯到最近的已存在目录、相对路径直接丢掉。
func TestPickInitial(t *testing.T) {
	dir := t.TempDir()

	t.Run("空与相对路径", func(t *testing.T) {
		for _, p := range []string{"", "  ", "relative\\a.docx"} {
			if got := pickInitial(p, false); got != "" {
				t.Errorf("pickInitial(%q) = %q, want 空", p, got)
			}
		}
	})

	t.Run("存在的目录", func(t *testing.T) {
		if got := pickInitial(dir, false); got != dir {
			t.Errorf("pickInitial(dir) = %q, want %q", got, dir)
		}
	})

	t.Run("父目录存在的不存在文件", func(t *testing.T) {
		p := filepath.Join(dir, "还不存在.docx")
		if got := pickInitial(p, false); got != p {
			t.Errorf("应当原样保留（保存框要靠它预填文件名）: got %q, want %q", got, p)
		}
	})

	t.Run("父目录也不存在", func(t *testing.T) {
		p := filepath.Join(dir, "x", "y", "a.docx")
		if got := pickInitial(p, false); got != dir {
			t.Errorf("应当上溯到 %q，got %q", dir, got)
		}
	})

	t.Run("选目录时只认目录", func(t *testing.T) {
		// 指向一个文件：目录模式落到它所在的目录
		f := filepath.Join(dir, "a.docx")
		if err := os.WriteFile(f, []byte("x"), 0o600); err != nil {
			t.Fatal(err)
		}
		if got := pickInitial(f, true); got != dir {
			t.Errorf("pickInitial(文件, 目录模式) = %q, want %q", got, dir)
		}
		// 不存在的目录：也上溯到最近的已存在目录，而不是把不存在的路径交给 SetFolder
		if got := pickInitial(filepath.Join(dir, "nope"), true); got != dir {
			t.Errorf("pickInitial(不存在的目录) = %q, want %q", got, dir)
		}
	})
}

// TestPickDirRejectsNonLocal 选目录那条路由同样只认本机（它原来看的是同一道门）。
func TestPickDirRejectsNonLocal(t *testing.T) {
	r := httptest.NewRequest("POST", "/api/pickdir", strings.NewReader(`{}`))
	r.RemoteAddr = "192.168.1.20:5886"
	r.Host = "192.168.1.20:5886"
	rec := httptest.NewRecorder()
	(&Server{}).hPickDir(rec, r)
	if rec.Code != http.StatusForbidden {
		t.Fatalf("code = %d, want 403（body=%s）", rec.Code, rec.Body.String())
	}
}
