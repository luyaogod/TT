package web

import (
	"net"
	"net/http"
	"strings"
)

// hostIsLocal 判断请求的 Host 头是否指向本机。
//
// 只查 RemoteAddr 挡不住 DNS rebinding：攻击者的域名解析到 127.0.0.1 之后，浏览器发出的
// 请求确实来自 127.0.0.1（RemoteAddr 过得了那道校验），但 Host 是 evil.com —— 同源策略
// 因此把响应归给 evil.com，攻击者能直接读到本机目录名。所以 Host 必须是回环地址或
// localhost。局域网用 IP 访问的请求在这步之前已经被 RemoteAddr 挡掉，不会误伤。
func hostIsLocal(r *http.Request) bool {
	h := strings.ToLower(r.Host)
	if h == "" {
		return false
	}
	if host, _, err := net.SplitHostPort(h); err == nil {
		h = host
	}
	// IPv6 的方括号、DNS 名的结尾点都得先去掉再比对。
	h = strings.Trim(strings.TrimSuffix(h, "."), "[]")
	if h == "localhost" {
		return true
	}
	ip := net.ParseIP(h)
	return ip != nil && ip.IsLoopback()
}
