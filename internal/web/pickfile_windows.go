//go:build windows

package web

import (
	"sync"

	"golang.org/x/sys/windows"
)

var dpiOnce sync.Once

// prepareDialog 在弹系统对话框之前把本进程声明成 per-monitor DPI 感知（V2）。
//
// 为什么必须做：进程不声明时 Windows 把它当 DPI-unaware —— 对话框按 96 DPI 渲染，
// 再由系统整体位图放大到实际缩放（125%/150%），框里的字就是糊的。用户看到的
// "Electron 弹的很清楚、tt 弹的很模糊"就是这一条：Electron 的 exe 带
// per-monitor v2 manifest，而 go build 出来的 exe 没有 manifest。
//
// 只影响本进程自己的窗口：tt 除了这些系统对话框没有别的窗口，服务、控制台与浏览器里
// 的界面都不受影响。必须在进程创建任何窗口之前调用 —— tt 是控制台程序，没有窗口，
// 所以放在弹框前调用就够了。失败也不致命：退回系统默认的模糊版本，功能不变。
func prepareDialog() {
	dpiOnce.Do(func() {
		if user32 := windows.NewLazySystemDLL("user32.dll"); user32.NewProc("SetProcessDpiAwarenessContext").Find() == nil {
			// DPI_AWARENESS_CONTEXT_PER_MONITOR_AWARE_V2 == -4（Win10 1703+）
			if r, _, _ := user32.NewProc("SetProcessDpiAwarenessContext").Call(uintptr(^uintptr(3))); r != 0 {
				return
			}
		}
		// 老系统退路：Win8.1 的 shcore，2 = PROCESS_PER_MONITOR_DPI_AWARE
		if shcore := windows.NewLazySystemDLL("shcore.dll"); shcore.NewProc("SetProcessDpiAwareness").Find() == nil {
			shcore.NewProc("SetProcessDpiAwareness").Call(2)
		}
	})
}

// foregroundWindow 取当前前台窗口，作为对话框的属主。
//
// 为什么要它：服务端弹的框没有属主就不是模态 —— 可能掉到浏览器/桌面版窗口后面，
// 用户点页面也没反应，看着像卡死。用户点"浏览"那一刻，前台窗口就是发起请求的那个
// 窗口，所以在请求到达时取一次即可，不需要让桌面壳把窗口句柄回传给服务端。
//
// 取不到（没有前台窗口、或请求来自其它会话）就返回 false，退化成无属主。
// 有些受限环境里把外来窗口当属主会让 IFileDialog::Show 直接失败 —— 调用方要按
// "带属主失败就无属主重试一次"处理（见 pickOnce）。
func foregroundWindow() (uintptr, bool) {
	h := windows.GetForegroundWindow()
	if h == 0 {
		return 0, false
	}
	return uintptr(h), true
}
