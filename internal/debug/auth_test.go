package debug

import (
	"net/http"
	"net/http/httptest"
	"testing"

	"github.com/luyaogod/TT/internal/localauth"
)

func TestDebugServerAuthToken(t *testing.T) {
	s := NewServer(&Config{Listen: "127.0.0.1:0"}, nil, "")
	s.SetAuthToken("debug-launch-secret")
	h := s.Handler()

	rec := httptest.NewRecorder()
	h.ServeHTTP(rec, httptest.NewRequest(http.MethodGet, "http://127.0.0.1/api/status", nil))
	if rec.Code != http.StatusUnauthorized {
		t.Fatalf("独立调试服务无令牌应 401，得 %d", rec.Code)
	}

	req := httptest.NewRequest(http.MethodGet, "http://127.0.0.1/api/status", nil)
	req.Header.Set(localauth.HeaderName, localauth.Bearer("debug-launch-secret"))
	rec = httptest.NewRecorder()
	h.ServeHTTP(rec, req)
	if rec.Code != http.StatusOK {
		t.Fatalf("带令牌的 /api/status 应 200，得 %d: %s", rec.Code, rec.Body.String())
	}

	req = httptest.NewRequest(http.MethodGet, "http://127.0.0.1/", nil)
	req.Header.Set(localauth.HeaderName, localauth.Bearer("debug-launch-secret"))
	rec = httptest.NewRecorder()
	h.ServeHTTP(rec, req)
	if rec.Code != http.StatusNotFound {
		t.Fatalf("独立调试服务不再提供网页，根路径应 404，得 %d", rec.Code)
	}
}
