//go:build !windows

package web

// prepareDialog 在非 Windows 上没有要做的事：没有 manifest / DPI 虚拟化这一套，
// zenity 在 Linux 上交给 zenity 命令，在 macOS 上交给 osascript。
func prepareDialog() {}

// foregroundWindow 只在 Windows 上需要：其它平台的 zenity 走 zenity 命令/osascript，
// 没有"属主窗口句柄"这一说（Attach 在 Unix 上收的是 X11 窗口 id）。
func foregroundWindow() (uintptr, bool) {
	return 0, false
}
