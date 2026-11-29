package web

import (
	"fmt"
	"net/http"
)

// hPickDir 在本机弹出系统"选择文件夹"对话框，返回用户选中的绝对路径。
//
// 它和 /api/fs/pick（选文件）共用同一个原语（见 pickfile.go），只是固定为目录模式。
// 原来这条走 PowerShell 的 Shell.Application.BrowseForFolder：每次点按钮起一个
// powershell.exe、弹的是老式文件夹树、中文路径还要单独设控制台编码。换成 IFileDialog
// 之后与资源管理器一致，也不再需要子进程。
//
// 为什么不让浏览器自己选：<input type="file" webkitdirectory> 只给 File 对象，
// 拿不到绝对路径；File System Access API 的 showDirectoryPicker 也只给 handle。
// TT 的镜像目录要让 CLI 也能用，必须是真实路径，所以只能由服务端起这个对话框。
//
// 前端现在更常用自绘的 DirPicker（走 /api/fs/list）；这条留给"必须拿到绝对路径"
// 又不想自己画列表的地方（脚本、插件）。
//
// 安全边界：这个对话框会阻塞在服务端进程里，且能读到用户文件系统的路径，
// 因此和 /api/shutdown 一样只接受本机回环请求。服务默认就绑 127.0.0.1。
func (s *Server) hPickDir(w http.ResponseWriter, r *http.Request) {
	if !isLoopback(r.RemoteAddr) || !hostIsLocal(r) {
		writeErr(w, http.StatusForbidden, fmt.Errorf("/api/pickdir 只接受本机请求"))
		return
	}
	var req struct {
		Initial string `json:"initial"`
		Title   string `json:"title"`
	}
	// 老调用方可能不带请求体（只要弹框就够）：体解析失败不算错。
	if r.Body != nil {
		_ = decodeBody(r, &req)
	}
	if !pickMu.TryLock() {
		writeErr(w, http.StatusConflict, fmt.Errorf("文件夹选择器已经打开，请在系统窗口里选完或取消"))
		return
	}
	defer pickMu.Unlock()

	ans, err := pickOnce(r.Context(), pickRequest{
		Title:   req.Title,
		Initial: req.Initial,
		Dir:     true,
	})
	if err != nil {
		writeErr(w, http.StatusInternalServerError, err)
		return
	}
	resp := pickResp{OK: true}
	if ans.Canceled || ans.Path == "" {
		resp.Canceled = true
	} else {
		resp.Path = ans.Path
	}
	writeJSON(w, http.StatusOK, resp)
}
