# installer — TT Desktop 安装包共用文案

TT 只保留 Desktop 一个受支持的产品入口。安装包定义在
[desktop/installer/tt-desktop.iss](../desktop/installer/tt-desktop.iss)，
本目录只保留它引用的中文文案 [zh-CN-messages.iss](zh-CN-messages.iss) 与图标。

已删除 CLI 安装版及其 `build_cli_setup.bat` / `installer/tt-cli.iss`：
独立 CLI 不再发布。Desktop 内置的 `tt.exe` 仍可在「设置 → 应用设置」加入用户 PATH，
供调试技能、插件命令和 Agent 工作流使用。

## 判据

```bash
make desktop-dist   # → dist/TT-Desktop-<版本>-x64-Setup.exe + TT-Desktop-<版本>-x64.zip
```

装一次、卸一次，确认不需要管理员、配置落在 `%APPDATA%\tt`、
卸载后程序文件清理且用户配置和镜像仍按卸载选择保留。

## 细节去哪

- 桌面版安装包定义 → [../desktop/installer/tt-desktop.iss](../desktop/installer/tt-desktop.iss)
- 共享载荷 → [../build_payload.bat](../build_payload.bat)
- 桌面产物打包 → [../build_desktop.bat](../build_desktop.bat)
