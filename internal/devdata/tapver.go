package devdata

// .tap / .tsd / .vfy 根元素的属性读写。
//
// 为什么必须"只动根元素"：`ver="N"` 在同一份 .tap 里还会出现在 <point> 与 <section> 上
// （实测一份 18,671 行的 .tap 里有 4 处），裸字符串替换会把加点版本一起改掉。
// 机理与事故现场见 `.agents/docs/t100/codegen/01-server/version-channel/README.md` §5.2。
//
// 这三个文件的根元素名不同（.tap/.vfy 是 <add_points>，.tsd 的根名各版可能不同），
// 所以这里不写死名字：取"行首第一个标签"当根，属性只在它的区间里找。

import (
	"fmt"
	"regexp"
	"strconv"
	"strings"
)

var (
	// 根元素：行首（允许缩进）的第一个标签。
	reRootTag = regexp.MustCompile(`(?m)^[\t ]*<([A-Za-z_][A-Za-z0-9_.-]*)\b([^>]*)>`)
	// ver 属性。前面的 \b 很关键：`designer_ver` / `erpver` 里也有 "ver"，
	// 但有下划线/字母相连，不构成词边界，所以不会被误命中。
	reVerAttr = regexp.MustCompile(`\bver="(\d+)"`)
)

// rootAttrs 返回根元素属性串在原数据里的区间 [start,end)。
func rootAttrs(data []byte) (start, end int, ok bool) {
	loc := reRootTag.FindSubmatchIndex(data)
	if loc == nil {
		return 0, 0, false
	}
	// FindSubmatchIndex: [全文起, 全文止, 组1起, 组1止, 组2起, 组2止]
	return loc[4], loc[5], true
}

// RootTagName 返回根元素名；不是可识别的加点文件时返回 ""。
func RootTagName(data []byte) string {
	m := reRootTag.FindSubmatch(data)
	if m == nil {
		return ""
	}
	return string(m[1])
}

// TapAttr 读根元素上某个属性的值（只读根，不碰子节点）。
func TapAttr(data []byte, attr string) (string, bool) {
	start, end, ok := rootAttrs(data)
	if !ok || strings.TrimSpace(attr) == "" {
		return "", false
	}
	re := regexp.MustCompile(`\b` + regexp.QuoteMeta(strings.TrimSpace(attr)) + `="([^"]*)"`)
	m := re.FindSubmatch(data[start:end])
	if m == nil {
		return "", false
	}
	return string(m[1]), true
}

// TapVer 读根元素的 ver —— 即**签出版次**（CODE 对应 dzaf_t.dzaf004，SPEC 对应 dzaf003）。
//
// 读不到时返回 (0,false)；调用方不应把 0 当成"版次 0"，那是两件事。
func TapVer(data []byte) (int, bool) {
	s, ok := TapAttr(data, "ver")
	if !ok {
		return 0, false
	}
	n, err := strconv.Atoi(strings.TrimSpace(s))
	if err != nil {
		return 0, false
	}
	return n, true
}

// SetTapVer 只改写根元素上的 ver，其余字节原样保留。
//
// 不要用这条路去"造签出包" —— 它只是把版次数字对齐，签出包内的 .tap 是 adzp110
// 重新生成的，形态与服务器副本不同（见 version-channel/README.md §4）。
func SetTapVer(data []byte, ver int) ([]byte, error) {
	start, end, ok := rootAttrs(data)
	if !ok {
		return nil, fmt.Errorf("不是可识别的加点文件（找不到根元素）")
	}
	attrs := data[start:end]
	loc := reVerAttr.FindIndex(attrs)
	if loc == nil {
		return nil, fmt.Errorf("根元素上没有可改写的 ver 属性")
	}
	newAttr := fmt.Sprintf(`ver="%d"`, ver)
	out := make([]byte, 0, len(data)+len(newAttr))
	out = append(out, data[:start+loc[0]]...)
	out = append(out, newAttr...)
	out = append(out, data[start+loc[1]:]...)
	return out, nil
}
