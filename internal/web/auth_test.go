package web

import (
	"net/http"
	"net/http/httptest"
	"os"
	"path/filepath"
	"strings"
	"testing"
	"testing/fstest"

	"github.com/luyaogod/TT/internal/localauth"
)

func authTestServer(t *testing.T, token string, disableUI bool, shutdown ...func()) *Server {
	t.Helper()
	path := filepath.Join(t.TempDir(), "config.json")
	if err := os.WriteFile(path, []byte(`{"schemaVersion":4,"hosts":{"sshs":[]}}`), 0o600); err != nil {
		t.Fatal(err)
	}
	opt := Options{
		AuthToken:  token,
		DisableUI:  disableUI,
		ConfigPath: path,
		Version:    "test",
		DebugFS:    fstest.MapFS{"index.html": &fstest.MapFile{Data: []byte("<html>DESKTOP-SPA</html>")}},
		HostRPC: http.HandlerFunc(func(w http.ResponseWriter, _ *http.Request) {
			_, _ = w.Write([]byte("HOST-RPC-OWN-AUTH"))
		}),
	}
	if len(shutdown) > 0 {
		opt.Shutdown = shutdown[0]
	}
	return New(opt)
}

func authReq(h http.Handler, target, token string, cookie bool) *httptest.ResponseRecorder {
	req := httptest.NewRequest(http.MethodGet, target, nil)
	req.RemoteAddr = "127.0.0.1:54321"
	if token != "" {
		if cookie {
			req.AddCookie(&http.Cookie{Name: localauth.CookieName, Value: token})
		} else {
			req.Header.Set(localauth.HeaderName, localauth.Bearer(token))
		}
	}
	rec := httptest.NewRecorder()
	h.ServeHTTP(rec, req)
	return rec
}

func TestAuthGateProtectsDesktopSurface(t *testing.T) {
	const token = "this-launch-only-secret"
	s := authTestServer(t, token, false)
	h := s.Handler()

	for _, target := range []string{"/", "/debug/", "/api/hosts", "/api/health", "/debug/api/status"} {
		rec := authReq(h, target, "", false)
		if rec.Code != http.StatusUnauthorized {
			t.Fatalf("无凭据访问 %s 应 401，得 %d", target, rec.Code)
		}
		if strings.Contains(rec.Body.String(), "DESKTOP-SPA") {
			t.Fatalf("%s 的 401 响应泄露了 SPA", target)
		}
	}
	if rec := authReq(h, "/api/hosts", "wrong", false); rec.Code != http.StatusUnauthorized {
		t.Fatalf("错误令牌应 401，得 %d", rec.Code)
	}
	if rec := authReq(h, "/api/hosts", token, false); rec.Code != http.StatusOK {
		t.Fatalf("正确 Bearer 应通过，得 %d: %s", rec.Code, rec.Body.String())
	}
	rec := authReq(h, "/debug/", token, true)
	if rec.Code != http.StatusOK || !strings.Contains(rec.Body.String(), "DESKTOP-SPA") {
		t.Fatalf("Desktop 会话 Cookie 应能加载 SPA，得 %d: %s", rec.Code, rec.Body.String())
	}
}

func TestHostRPCKeepsItsOwnTokenAuth(t *testing.T) {
	h := authTestServer(t, "desktop-secret", false).Handler()
	rec := authReq(h, "/hostrpc/tt.host.v1.HostService/GetCapabilities", "", false)
	if rec.Code != http.StatusOK || rec.Body.String() != "HOST-RPC-OWN-AUTH" {
		t.Fatalf("HostRPC 不能要求桌面会话 Cookie，插件 token 认证应原样保留: %d %q", rec.Code, rec.Body.String())
	}
	rec = authReq(h, "/hostrpc/../api/hosts", "", false)
	if rec.Code != http.StatusUnauthorized {
		t.Fatalf("HostRPC 前缀不能借路径穿越绕过认证: %d %q", rec.Code, rec.Body.String())
	}
}

func TestCLIBackendDoesNotServeSPA(t *testing.T) {
	h := authTestServer(t, "cli-secret", true).Handler()
	if rec := authReq(h, "/debug/", "cli-secret", false); rec.Code != http.StatusNotFound {
		t.Fatalf("CLI 后端不应提供浏览器工作台，GET /debug/ = %d", rec.Code)
	}
	if rec := authReq(h, "/api/hosts", "cli-secret", false); rec.Code != http.StatusOK {
		t.Fatalf("CLI 带令牌应能访问自己的 API，得 %d: %s", rec.Code, rec.Body.String())
	}
}

func TestListenAndServeRequiresAuthToken(t *testing.T) {
	if _, err := authTestServer(t, "", false).ListenAndServe("127.0.0.1:0"); err == nil {
		t.Fatal("没有本地令牌时不能在网络上启动匿名管理面")
	}
}

func TestListenAndServeActuallyInstallsAuth(t *testing.T) {
	stopped := make(chan struct{})
	s := authTestServer(t, "network-secret", false, func() { close(stopped) })
	addr, err := s.ListenAndServe("127.0.0.1:0")
	if err != nil {
		t.Fatal(err)
	}
	base := "http://" + addr

	resp, err := http.Get(base + "/api/hosts")
	if err != nil {
		t.Fatal(err)
	}
	resp.Body.Close()
	if resp.StatusCode != http.StatusUnauthorized {
		t.Fatalf("真实监听无凭据应 401，得 %d（ListenAndServe 绕过了 Handler 认证）", resp.StatusCode)
	}

	req, _ := http.NewRequest(http.MethodGet, base+"/api/hosts", nil)
	req.Header.Set(localauth.HeaderName, localauth.Bearer("network-secret"))
	resp, err = http.DefaultClient.Do(req)
	if err != nil {
		t.Fatal(err)
	}
	resp.Body.Close()
	if resp.StatusCode != http.StatusOK {
		t.Fatalf("带令牌应 200，得 %d", resp.StatusCode)
	}

	req, _ = http.NewRequest(http.MethodPost, base+"/api/shutdown", nil)
	req.Header.Set(localauth.HeaderName, localauth.Bearer("network-secret"))
	resp, err = http.DefaultClient.Do(req)
	if err != nil {
		t.Fatal(err)
	}
	resp.Body.Close()
	<-stopped
}
