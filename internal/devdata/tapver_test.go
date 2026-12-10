package devdata

import (
	"bytes"
	"strings"
	"testing"
)

// 真实 .tap 的形态：声明 + 根元素 + 若干带 ver 的子节点。
// 子节点上的 ver（70/12）与 designer_ver 是本用例的重点 —— 它们绝不能被当成签出版次。
const sampleTap = `<?xml version="1.0" encoding="UTF-8" standalone="no"?>
<add_points prog="axcq513" std_prog="axcq513" erpver="3.0" module="CXC" ver="3" env="c" zone="toptst" booking="Y" type="M" identity="c" section_flag="Y" designer_ver="1.0" login_user="tiptop" std_section_verify="N" std_to_cus="Y" pre_compile="Y" topind="sd">
  <point name="function.axcq513_default" order="1" ver="70" status="u">
<![CDATA[
PRIVATE FUNCTION axcq513_default()
]]>
  </point>
  <section id="axcq513.global" ver="12" status="u">
  </section>
</add_points>
`

func TestTapVer_ReadsRootOnly(t *testing.T) {
	ver, ok := TapVer([]byte(sampleTap))
	if !ok || ver != 3 {
		t.Fatalf("TapVer = (%d,%v)，期望 (3,true)", ver, ok)
	}
	if got := RootTagName([]byte(sampleTap)); got != "add_points" {
		t.Fatalf("RootTagName = %q，期望 add_points", got)
	}
	if v, ok := TapAttr([]byte(sampleTap), "type"); !ok || v != "M" {
		t.Fatalf("type = (%q,%v)，期望 (M,true)", v, ok)
	}
	// designer_ver 里含 "ver"，不能被 \bver=" 命中。
	if v, ok := TapAttr([]byte(sampleTap), "designer_ver"); !ok || v != "1.0" {
		t.Fatalf("designer_ver = (%q,%v)，期望 (1.0,true)", v, ok)
	}
}

// 没有 XML 声明（服务器 dzx 里的那份就是这种形态）也要能读。
func TestTapVer_NoDeclaration(t *testing.T) {
	data := strings.Replace(sampleTap, `<?xml version="1.0" encoding="UTF-8" standalone="no"?>`+"\n", "", 1)
	ver, ok := TapVer([]byte(data))
	if !ok || ver != 3 {
		t.Fatalf("TapVer = (%d,%v)，期望 (3,true)", ver, ok)
	}
}

func TestTapVer_NotAnAddPointsFile(t *testing.T) {
	if _, ok := TapVer([]byte("hello world\n")); ok {
		t.Fatal("普通文本不该读出 ver")
	}
	if _, ok := TapVer(nil); ok {
		t.Fatal("nil 不该读出 ver")
	}
}

func TestSetTapVer_OnlyRootAndBytesPreserved(t *testing.T) {
	old := []byte(sampleTap)
	out, err := SetTapVer(old, 4)
	if err != nil {
		t.Fatalf("SetTapVer: %v", err)
	}
	// 根上的 ver 改了
	if ver, ok := TapVer(out); !ok || ver != 4 {
		t.Fatalf("改后 TapVer = (%d,%v)，期望 (4,true)", ver, ok)
	}
	// 子节点的 ver 原样
	if !bytes.Contains(out, []byte(`ver="70"`)) || !bytes.Contains(out, []byte(`ver="12"`)) {
		t.Fatal("子节点上的 ver 被改坏了")
	}
	// 等长替换（3 → 4 同为一位数），其余字节完全一致
	if len(out) != len(old) {
		t.Fatalf("长度变了：%d → %d", len(old), len(out))
	}
	want := bytes.Replace(old, []byte(`module="CXC" ver="3"`), []byte(`module="CXC" ver="4"`), 1)
	if !bytes.Equal(out, want) {
		t.Fatal("除根元素 ver 之外的字节被改动了")
	}
}

// 位数变化（9 → 10）只应增加 1 个字节，且仍然只动根。
func TestSetTapVer_WidthChange(t *testing.T) {
	out, err := SetTapVer([]byte(sampleTap), 10)
	if err != nil {
		t.Fatalf("SetTapVer: %v", err)
	}
	if len(out) != len(sampleTap)+1 {
		t.Fatalf("长度 %d，期望 %d", len(out), len(sampleTap)+1)
	}
	if ver, ok := TapVer(out); !ok || ver != 10 {
		t.Fatalf("TapVer = (%d,%v)，期望 (10,true)", ver, ok)
	}
}

func TestSetTapVer_Errors(t *testing.T) {
	if _, err := SetTapVer([]byte("not xml"), 3); err == nil {
		t.Fatal("非加点文件应当报错")
	}
	if _, err := SetTapVer([]byte(`<add_points prog="x">`+"\n"), 3); err == nil {
		t.Fatal("根元素没有 ver 时应当报错")
	}
}
