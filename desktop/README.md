# desktop — TT Desktop（Electron 壳）

**只做壳，不做业务。** 一个窗口、一个单实例锁、一个后台子进程、一次收尾 —— 界面与全部接口
来自桌面私有 Go 服务。TT 只保留 Desktop 作为受支持的产品入口；现有 React SPA 仅作为
Desktop 的内部渲染层，不再有浏览器版工作台。

每次启动的 `tt serve` 由壳带 `TT_DESKTOP=1` 拉起为隔离实例：不读写 CLI 的
`.tt-serve.json`、不附着任何已运行的命令行服务。服务把本次随机访问令牌经就绪 JSON
交给主进程，主进程设为 HttpOnly / SameSite=Strict Cookie 后加载页面；普通浏览器没有
令牌，无法打开界面或调用管理 API。壳自身的 API 调用（检查更新、收尾）走 Bearer 头。

启动时**不弹任何窗口**：本地服务就绪后直接开主窗（工作台）；起不来才转失败页。

```
desktop/
├─ package.json          私有包；version 与仓库 VERSION 同步（make version-check 管）
├─ electron-builder.yml  appId / productName / 应用目录（--dir）/ extraResources
├─ .npmrc                npm 镜像（electron 运行时另由 ELECTRON_MIRROR 指，见下）
├─ build/icon.ico        窗口与安装包图标（沿用 installer/icon.ico）
├─ src/main.js           生命周期、单实例、窗口、标题栏按钮配色、外链、日志、IPC
├─ src/serve.js          起服务 / 等就绪 / 解析启动令牌 / 判断所有权 / 收尾（纯 Node，可单测）
├─ src/failure.html      失败页（无边框；服务起不来 / 服务退出 / 界面进程退出时才出现）
├─ src/preload.cjs       只挂给失败页这个本地窗口
├─ src/shell-preload.cjs 主窗口的白名单窗口 API（换色 / 打开数据目录 / 检查更新…）
├─ scripts/dev.mjs       npm run dev
├─ scripts/check-syntax.mjs  语法闸门（main.js 没法单测，但语法错会让它双击没反应）
└─ test/                 node --test（纯 Node，不启 Electron：serve 契约 + 启动顺序 + 插件页隔离）
```

## 与 Go 侧的契约

这些契约一条都不能改，改了就是壳与服务对不上（见 [../internal/cli/debug/serve_ready.go](../internal/cli/debug/serve_ready.go)）：

| 契约 | 谁提供 | 壳拿它做什么 |
|---|---|---|
| `--ready-json` | `tt serve --foreground`（`TT_DESKTOP=1`） | 读**一行** JSON 拿真实地址（端口会顺延）、pid、配置路径与本次启动的 `authToken`。Desktop 每次都是自持的隔离实例，不附着、不写共享状态；令牌只能留在父子进程管道与内存中，不能进日志或 URL |
| `--exit-on-stdin-close` | 同上 | 壳被强杀 → 管道关闭 → 服务自己优雅退出，不留隐形 `tt.exe` 占着端口 |
| `<exe目录>\.desktop` | `build_desktop.bat` | 让 `tt update` 认出"这份二进制随桌面版安装"，拒绝命令行自替（`KindDesktop`） |
| `tt_local_session` Cookie | 壳主进程设置 | 渲染页与 WebSocket 的本地访问凭据；`HttpOnly`，普通浏览器拿不到 |

## 窗口外观（标题栏是应用自己画的）

原生标题栏与菜单在桌面版里**收掉**：Windows 的标题栏/菜单栏只跟**系统**明暗走，而 tt 的主题是
应用内设置（默认暗色）。两者会打起来 —— 深色的工作面顶着一张白条。

所以：

- `BrowserWindow` 用 `titleBarStyle: 'hidden'` + `titleBarOverlay`：右上角三颗按钮仍是
  **原生**的（窗口贴靠、高 DPI 绘制都交给系统），配色由 SPA 通过 `desktopShell.setTheme(dark)` 改；
- 标题栏与菜单由 SPA 自己画：[../web/app/src/DesktopTitleBar.tsx](../web/app/src/DesktopTitleBar.tsx)，
  高度 36px，与 `main.js` 的 `TITLEBAR_HEIGHT` 必须一致；
- 主窗口的 preload 只有一份**白名单窗口 API**（`src/shell-preload.cjs`），业务数据一条都不经过它；
- 失败页是**无边框**的（它不是正常工作画面，顶一条系统浅色标题栏会闪）。

## 跑起来

```bash
cd web && npm run build          # Desktop 渲染层产物（后端把它嵌进二进制；也可用 TT_WEB_DIR 指磁盘）
make build                       # 仓库根的 tt.exe
cd desktop && npm install        # 首次
node node_modules/electron/install.js   # 首次：electron 45 起运行时按需下载
npm run dev
```

开发时改渲染层不用重启壳：服务认 `TT_WEB_DIR`（见 [../main.go](../main.go)），重建 `web/dist`
后在窗口里 `Ctrl+R` 即可。壳的日志在 `%APPDATA%\TT Desktop\logs\desktop.log`。

## 打包

```bash
make desktop-dist   # = build_desktop.bat：共享载荷 → 依赖 → 检查 → electron-builder --dir → Inno Setup
```

产物落在仓库 `dist\`，**只有两个**：`TT-Desktop-<版本>-x64-Setup.exe`（Inno Setup，
用户级安装，不需要管理员）与 `TT-Desktop-<版本>-x64.zip`（免安装）。载荷由
[../build_payload.bat](../build_payload.bat) 生成到 `.tmp-build\tt-desktop-payload`，
再拷入 Desktop 并加上 `.desktop` 标记；不携带 `config.json`，配置落在 `%APPDATA%\tt`。

安装器统一 Inno Setup（`installer\tt-desktop.iss`）；electron-builder 只出 `--dir` 的应用目录，
NSIS 不再参与。免安装 zip 由 `tools/zip -flat` 打，解开就是应用目录。

镜像：`electron` 运行时与 electron-builder 的辅助二进制默认从 GitHub 取，
`build_desktop.bat` 里用 `ELECTRON_MIRROR` / `ELECTRON_BUILDER_BINARIES_MIRROR` 指到 npmmirror；
换网络环境改那两行即可。

## 两个目录别混

| 目录 | 放什么 |
|---|---|
| `%APPDATA%\tt` | **业务数据**：`config.json`、字典库、企业快照、源码镜像；CLI 后端另在此写 `.tt-serve.json`，Desktop 私有后端不读写它 |
| `%APPDATA%\TT Desktop` | **壳自己的**：窗口位置、`logs\desktop.log` |

## 判据

```bash
cd desktop && npm test     # 语法闸门 + serve.js 的单元测试（纯 Node，不启 Electron）
make version-check         # desktop/package.json 与 VERSION 同版
```

Electron 的窗口、菜单、退出收尾没法在 CI 里跑 —— **每次改 `main.js` 都要在真桌面上过一遍**
这几条（`node --test` 覆盖不到它们）：

1. 冷启动到出界面，全程不出现终端窗口、不弹加载页（服务就绪后直接出主窗）；
2. 关窗后任务管理器里没有残留的 `tt.exe`；
3. 任务管理器强杀壳，`tt.exe` 随之退出（stdin EOF）；
4. 命令行先 `tt serve` 再开壳：Desktop 仍启动自己的私有实例，不附着、不改 CLI 的状态；
5. 拔掉载荷（改名 `resources\tt`）后启动：出失败页，而不是白屏。
6. 命令行先 `tt debug serve` 再开壳：不黑屏、不打断旧调试会话；桌面在下一可用端口打开工作台。
7. 用系统浏览器访问 Desktop 本地地址（含 `/api/hosts`、`/debug/`）：无 Cookie 时 401，
   看不到界面，也不能调用管理 API；桌面窗口内全部页面和插件仍正常。
8. 桌面标题栏没有「在浏览器中打开」，只有内置 tt 的 `tt serve`（无界面）仍可供 CLI 使用。

## 细节去哪

- 服务的启动/单实例/端口顺延 → [../internal/cli/README.md](../internal/cli/README.md)
- 页面的挂载与接口 → [../internal/web/README.md](../internal/web/README.md)
- 安装形态与自更新 → [../internal/update/README.md](../internal/update/README.md)
- 前端 → [../web/README.md](../web/README.md)
