package task

// `tt dev deliver` 的命令层测试：环境/工作区的解析与三条拒绝的退出码。
// 交付本身的字节与不变量在 taskws 包钉（deliver_test.go），这里只钉"命令层把它们接对了"。

import (
	"encoding/json"
	"os"
	"path/filepath"
	"strings"
	"testing"

	"github.com/luyaogod/TT/internal/cli/common"
	"github.com/luyaogod/TT/internal/dev/taskws"
	"github.com/luyaogod/TT/internal/dev/testutil"
)

// deliverCfg 写一份只带 hosts.sshs 的配置（workspace 为空 = 没配）。
func deliverCfg(t *testing.T, env, workspace string) string {
	t.Helper()
	host := map[string]any{
		"name": env, "host": "10.0.0.1", "port": 22, "user": "tiptop", "password": "p",
	}
	if workspace != "" {
		host["workspace"] = workspace
	}
	b, err := json.Marshal(map[string]any{"hosts": map[string]any{"sshs": []any{host}}})
	if err != nil {
		t.Fatalf("造配置: %v", err)
	}
	path := filepath.Join(t.TempDir(), "config.json")
	if err := os.WriteFile(path, b, 0o644); err != nil {
		t.Fatalf("写配置: %v", err)
	}
	t.Setenv("TT_CONFIG", path)
	return path
}

// appliedFx 造一个"apply 过"的工作区（与 verbs_test 里造 unlock 后续态同一套做法）。
func appliedFx(t *testing.T) *fx {
	t.Helper()
	f := newFx(t)
	replacePkg(t, f, testutil.NormalEntriesWith(fxProg, map[string]string{"env": "s"}))
	reexportWsFromPkg(t, f)
	return f
}

// setEnv 固定本次命令看到的环境名（命令层直接读 common.Env，没有 root 绑定）。
func setEnv(t *testing.T, env string) {
	t.Helper()
	old := common.Env
	common.Env = env
	t.Cleanup(func() { common.Env = old })
}

// TestDeliverCommand: 环境从配置解析到工作区目录，包落到 <工作区>\tt\<程序>(c).tzc。
func TestDeliverCommand(t *testing.T) {
	ws := t.TempDir()
	deliverCfg(t, fxEnv, ws)
	setFormat(t, false) // JSON
	setEnv(t, fxEnv)
	f := appliedFx(t)

	code, out, _, err := runCmd(t, newDeliverCmd, "--dir", f.root)
	if code != 0 {
		t.Fatalf("退出码 = %d（err=%v）\n%s", code, err, out)
	}
	envl := decodeEnvelope(t, out)
	if envl["env"] != fxEnv {
		t.Errorf("信封 env = %v，期望 %q", envl["env"], fxEnv)
	}
	data := dataOf(t, envl)
	want := filepath.Join(ws, taskws.DeliverDirName, fxProg+"(c).tzc")
	if got, _ := data["target"].(string); got != want {
		t.Errorf("target = %q，想要 %q", got, want)
	}
	if _, serr := os.Stat(want); serr != nil {
		t.Fatalf("交付目标没落盘: %v", serr)
	}
}

// TestDeliverCommand_NoWorkspace: 环境没配工作区目录 = 配置/用法问题（退 2），要指到设置页。
func TestDeliverCommand_NoWorkspace(t *testing.T) {
	deliverCfg(t, fxEnv, "")
	setFormat(t, false)
	setEnv(t, fxEnv)
	f := appliedFx(t)

	code, _, _, err := runCmd(t, newDeliverCmd, "--dir", f.root)
	if code != exitUsage {
		t.Fatalf("退出码 = %d，期望 2（err=%v）", code, err)
	}
	if err == nil || !strings.Contains(err.Error(), "工作区目录") {
		t.Errorf("错误文案应指到工作区目录：%v", err)
	}
}

// TestDeliverCommand_Unapplied: 没 apply 就交付 → 退 4，且不该在工作区里留下任何东西。
func TestDeliverCommand_Unapplied(t *testing.T) {
	ws := t.TempDir()
	deliverCfg(t, fxEnv, ws)
	setFormat(t, false)
	setEnv(t, fxEnv)
	f := newFx(t)

	code, _, _, err := runCmd(t, newDeliverCmd, "--dir", f.root)
	if code != exitRefused {
		t.Fatalf("退出码 = %d，期望 4（err=%v）", code, err)
	}
	if err == nil || !strings.Contains(err.Error(), "还没 apply") {
		t.Errorf("错误文案应说清「还没 apply」：%v", err)
	}
	if _, serr := os.Stat(filepath.Join(ws, taskws.DeliverDirName)); serr == nil {
		t.Error("被拒的交付还在设计器工作区里建了目录")
	}
}

// TestDeliverCommand_DryRun: --dry-run 只算路径，不建目录、不落文件。
func TestDeliverCommand_DryRun(t *testing.T) {
	ws := t.TempDir()
	deliverCfg(t, fxEnv, ws)
	setFormat(t, false)
	setEnv(t, fxEnv)
	f := appliedFx(t)

	code, out, _, err := runCmd(t, newDeliverCmd, "--dir", f.root, "--dry-run")
	if code != 0 {
		t.Fatalf("退出码 = %d（err=%v）\n%s", code, err, out)
	}
	data := dataOf(t, decodeEnvelope(t, out))
	if dry, _ := data["dryRun"].(bool); !dry {
		t.Errorf("dryRun = %v，期望 true", data["dryRun"])
	}
	if _, serr := os.Stat(filepath.Join(ws, taskws.DeliverDirName)); serr == nil {
		t.Error("dry-run 建了交付目录")
	}
}
