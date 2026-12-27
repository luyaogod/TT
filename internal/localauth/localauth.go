// Package localauth 保护 TT 的本地 HTTP 表面：只有持有本次服务启动令牌的
// Desktop 渲染进程或本机 `tt` 控制端才能访问，普通浏览器不能打开工作台或管理 API。
//
// 令牌由服务进程每次启动时随机生成，只放进两条受控通道：
//   - Desktop：就绪 JSON 经父子进程管道交给 Electron，主进程再设为 HttpOnly Cookie；
//   - CLI：随 .tt-serve.json（仅 CLI 共享服务）落盘，客户端用 Authorization 头发送。
//
// 不提供“没有令牌也放行”的开关。没有配置令牌的纯 httptest handler 仍由测试直接调用；
// 生产网络入口（web.ListenAndServe / debug serve）必须显式配置令牌。
package localauth

import (
	"crypto/rand"
	"crypto/subtle"
	"encoding/base64"
	"net/http"
	"strings"
)

const (
	// CookieName 是 Desktop 渲染进程访问本地服务用的会话 Cookie。
	CookieName = "tt_local_session"
	// HeaderName 是 CLI 访问本地服务用的 Bearer 令牌头。
	HeaderName = "Authorization"
)

// NewToken 生成 32 字节随机会话令牌。crypto/rand 失败时不能退化成弱令牌。
func NewToken() (string, error) {
	b := make([]byte, 32)
	if _, err := rand.Read(b); err != nil {
		return "", err
	}
	return base64.RawURLEncoding.EncodeToString(b), nil
}

// Bearer 返回 Authorization 头值。
func Bearer(token string) string { return "Bearer " + token }

// Authorized 判断请求是否携带本次服务的有效令牌。
// Desktop 走 Cookie（页面 WebSocket 也会自动带），CLI 走 Bearer 头。
func Authorized(r *http.Request, token string) bool {
	if token == "" {
		return false
	}
	got := ""
	if h := strings.TrimSpace(r.Header.Get(HeaderName)); strings.HasPrefix(h, "Bearer ") {
		got = strings.TrimSpace(strings.TrimPrefix(h, "Bearer "))
	}
	if got == "" {
		if c, err := r.Cookie(CookieName); err == nil {
			got = c.Value
		}
	}
	return subtle.ConstantTimeCompare([]byte(got), []byte(token)) == 1
}

// Protect 用令牌保护 next。skip 用于保留自带认证的独立入口（目前只有使用插件
// 实例令牌的 /hostrpc/）。token 为空时 fail closed，绝不退化成匿名访问。
func Protect(next http.Handler, token string, skip func(*http.Request) bool) http.Handler {
	return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		if skip != nil && skip(r) {
			next.ServeHTTP(w, r)
			return
		}
		if !Authorized(r, token) {
			w.Header().Set("Content-Type", "application/json; charset=utf-8")
			w.Header().Set("Cache-Control", "no-store")
			w.Header().Set("X-Content-Type-Options", "nosniff")
			w.WriteHeader(http.StatusUnauthorized)
			_, _ = w.Write([]byte(`{"ok":false,"code":"LOCAL_AUTH_REQUIRED","error":"TT 本地服务只接受 TT Desktop 或已授权的本机 tt 控制端访问"}` + "\n"))
			return
		}
		next.ServeHTTP(w, r)
	})
}
