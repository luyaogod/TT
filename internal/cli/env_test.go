package cli

// envView 是 `tt env list/show --json` 的形状。这里只钉**工作区目录**这一列：
// 交付（tt dev deliver）按环境取它，缺了就只能去翻 config.json。

import (
	"encoding/json"
	"strings"
	"testing"

	"github.com/luyaogod/TT/internal/config"
)

func TestEnvViewsIncludeWorkspace(t *testing.T) {
	h := config.Hosts{SSHs: []config.NamedSsh{
		{Name: "甲", Workspace: `D:\t100_wrok_dir\109\35\`},
		{Name: "乙"},
	}}
	v := envViews(&h)
	if len(v) != 2 {
		t.Fatalf("envViews 返回 %d 条，期望 2", len(v))
	}
	if v[0].Workspace != `D:\t100_wrok_dir\109\35\` {
		t.Errorf("工作区没带出来: %q", v[0].Workspace)
	}
	// 没配就留空（JSON 里 omitempty 不出现），不要在列表里编一个占位值。
	if v[1].Workspace != "" {
		t.Errorf("没配工作区的环境不该有值: %q", v[1].Workspace)
	}

	b, err := json.Marshal(v[0])
	if err != nil {
		t.Fatal(err)
	}
	if !strings.Contains(string(b), `"workspace"`) {
		t.Errorf("JSON 里应有 workspace 键: %s", b)
	}
}

func TestWorkspaceText(t *testing.T) {
	if got := workspaceText(""); !strings.Contains(got, "未配置") || !strings.Contains(got, "设置页") {
		t.Errorf("没配时应指到设置页: %q", got)
	}
	if got := workspaceText(`D:\ws`); got != `D:\ws` {
		t.Errorf("配了应原样输出: %q", got)
	}
}
