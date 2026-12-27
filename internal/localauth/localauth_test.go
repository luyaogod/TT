package localauth

import (
	"net/http"
	"net/http/httptest"
	"strings"
	"testing"
)

func TestNewTokenIsRandomAndUsable(t *testing.T) {
	a, err := NewToken()
	if err != nil {
		t.Fatal(err)
	}
	b, err := NewToken()
	if err != nil {
		t.Fatal(err)
	}
	if a == "" || a == b || len(a) < 40 {
		t.Fatalf("令牌必须非空、足够长且每次不同: %q %q", a, b)
	}
}

func TestAuthorizedAcceptsHeaderOrCookieOnly(t *testing.T) {
	const token = "this-is-the-launch-token"
	cases := []struct {
		name   string
		header string
		cookie *http.Cookie
		want   bool
	}{
		{"无凭据", "", nil, false},
		{"错误 Bearer", Bearer("wrong"), nil, false},
		{"正确 Bearer", Bearer(token), nil, true},
		{"空 Bearer", "Bearer ", nil, false},
		{"正确 Cookie", "", &http.Cookie{Name: CookieName, Value: token}, true},
		{"错误 Cookie", "", &http.Cookie{Name: CookieName, Value: "wrong"}, false},
	}
	for _, c := range cases {
		t.Run(c.name, func(t *testing.T) {
			r := httptest.NewRequest(http.MethodGet, "http://127.0.0.1:28670/api/hosts", nil)
			if c.header != "" {
				r.Header.Set(HeaderName, c.header)
			}
			if c.cookie != nil {
				r.AddCookie(c.cookie)
			}
			if got := Authorized(r, token); got != c.want {
				t.Fatalf("Authorized = %v, want %v", got, c.want)
			}
		})
	}
	r := httptest.NewRequest(http.MethodGet, "http://127.0.0.1/api/hosts", nil)
	r.Header.Set(HeaderName, Bearer(token))
	if Authorized(r, "") {
		t.Fatal("未配置令牌时必须 fail closed")
	}
}

func TestProtectFailsClosedAndCanSkipHostRPC(t *testing.T) {
	next := http.HandlerFunc(func(w http.ResponseWriter, _ *http.Request) {
		_, _ = w.Write([]byte("OK"))
	})
	h := Protect(next, "secret", func(r *http.Request) bool {
		return strings.HasPrefix(r.URL.Path, "/hostrpc/")
	})

	rec := httptest.NewRecorder()
	h.ServeHTTP(rec, httptest.NewRequest(http.MethodGet, "http://127.0.0.1/debug/", nil))
	if rec.Code != http.StatusUnauthorized {
		t.Fatalf("无凭据状态 = %d, want 401", rec.Code)
	}
	if strings.Contains(rec.Body.String(), "OK") {
		t.Fatal("拒绝响应不能泄露后端内容")
	}

	rec = httptest.NewRecorder()
	req := httptest.NewRequest(http.MethodGet, "http://127.0.0.1/hostrpc/tt.host.v1.HostService/GetCapabilities", nil)
	h.ServeHTTP(rec, req)
	if rec.Code != http.StatusOK || rec.Body.String() != "OK" {
		t.Fatalf("Host API 应保留自己的认证链路: %d %q", rec.Code, rec.Body.String())
	}

	open := Protect(next, "", nil)
	rec = httptest.NewRecorder()
	open.ServeHTTP(rec, httptest.NewRequest(http.MethodGet, "http://127.0.0.1/api/hosts", nil))
	if rec.Code != http.StatusUnauthorized {
		t.Fatalf("空令牌必须 fail closed，得到 %d", rec.Code)
	}
}
