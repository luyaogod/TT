package cli

import (
	"encoding/json"
	"net/http"
	"net/http/httptest"
	"os"
	"path/filepath"
	"testing"

	"github.com/luyaogod/TT/internal/config"
)

// writeServeState 为桌面附着判断落一份最小状态文件。
func writeServeState(t *testing.T, dir, url, apiBase string) {
	t.Helper()
	b, err := json.Marshal(map[string]any{"pid": 4321, "url": url, "apiBase": apiBase})
	if err != nil {
		t.Fatal(err)
	}
	if err := os.WriteFile(filepath.Join(dir, config.ServeStateFileName), b, 0o600); err != nil {
		t.Fatal(err)
	}
}

// 桌面附着计划：统一服务直接附着；独立调试服务（可能还有活跃的调试会话）
// 不能被停掉，也不能附着（它不提供桌面 SPA），桌面应另起隔离的统一工作台。
func TestDesktopServePlan(t *testing.T) {
	dir := t.TempDir()

	// 还没人启动：交给后面的正常启动路径。
	if st, isolate := desktopServePlan(dir); st != nil || isolate {
		t.Fatalf("无实例时应正常启动: st=%+v isolate=%v", st, isolate)
	}

	standalone := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		switch r.URL.Path {
		case "/api/status":
			_, _ = w.Write([]byte(`{"server":"tdebug-debug"}`))
		case "/api/health":
			w.Header().Set("Content-Type", "application/json; charset=utf-8")
			w.WriteHeader(http.StatusNotFound)
			_, _ = w.Write([]byte(`{"ok":false,"error":{"code":"NOT_FOUND"}}`))
		default:
			http.NotFound(w, r)
		}
	}))
	defer standalone.Close()
	writeServeState(t, dir, standalone.URL, "")

	st, isolate := desktopServePlan(dir)
	if st != nil || !isolate {
		t.Fatalf("独立调试服务在跑时桌面应另起隔离实例: st=%+v isolate=%v", st, isolate)
	}

	unified := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		if r.URL.Path != "/api/health" {
			http.NotFound(w, r)
			return
		}
		_, _ = w.Write([]byte(`{"ok":true,"server":"tt-unified","debug":true}`))
	}))
	defer unified.Close()
	writeServeState(t, dir, unified.URL, "/debug")

	st, isolate = desktopServePlan(dir)
	if st == nil || st.URL != unified.URL || isolate {
		t.Fatalf("统一服务应可附着: st=%+v isolate=%v", st, isolate)
	}
}
