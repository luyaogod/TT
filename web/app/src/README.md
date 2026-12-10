# web/app/src — 应用源码

单页应用的全部实现，**扁平一层**，没有按类型再分子目录。文件数不多，扁平反而更好找。

## 外壳与布局

左边是「环境 → 会话」两级目录，右边是所选目标的面板（标题行 + Tab 条 + 内容）。
状态栏（`STATUS_BAR_H`）钉在**会话页**底部：它报的是这条会话的调试状态（停站/运行/空闲 +
接管按钮），环境树与设置页没有状态可报，所以不横跨整个壳子。
三块主面板（环境页 / 会话页 / 设置）**常驻挂载、只切换显隐**（`Shell.tsx` 的 `Pane`）——
编辑器、滚动位置、面板状态都不会因为切走再切回而丢。左侧目录可以收起（`tt.sidebarCollapsed`）。
收起/展开的按钮**只有一个家**：桌面版钉在自绘标题栏的最左上（`DesktopTitleBar.tsx`，panel-left），
侧栏收起与否都在原处；浏览器版没有那条标题栏，收起按钮才留在侧栏品牌行、收起后借主面板标题行
摆回展开入口。两处都只是渲染，状态与持久化只在外壳（`App.tsx`）。

```
左侧目录（可收起）│ 主面板：标题行 + Tab 条 + 内容
                 │ 会话页底部：状态栏（STATUS_BAR_H）
```

左树的会话行：**状态圆点**（灰=空闲 / 蓝=登录中 / 绿=运行中 / 橙=停站 / 红=已退出）+
名字，圆点与文字对齐父目录的文件夹图标那一列；悬停时右侧换成「结束会话」按钮。
状态只从 `GET /api/sessions` 来（绑着的那条用 store 里的实时状态盖一遍），树里不另存一份。

| 目标 | Tab |
|---|---|
| 环境页 | 创建会话 / 服务信息查询 / 集成服务检测 |
| 会话页 | Debug |
| 设置页 | 站点管理 / 数据字典 / 技能管理 / 插件管理 / DEBUG / 应用设置（`routing.ts` 的 `SETTINGS_SECTIONS`） |

环境页的「服务信息查询」是**已有画面原样搬进来的**（`WsLogView`），条件区按 T100 awsq990
的 QBE 排成四行三列（企业编号/发起端/起始时间/结束时间 + 服务端/服务名称/处理结果 + 查询）；
服务名称是开窗（`ServiceNamePicker`），处理结果是 SCC 239 下拉。
「集成服务检测」是 `WsTestView`：接口方式 → 集成方式 URL → 测试 → 结果小表 + Request/Response。
它复用 `LookupField`（开窗字段）与 `QueryTableDialog`/`FilterTable`（顶部过滤 + 表格弹窗）。
「创建会话」是**真动作**：填 ENT + 作业编号 → `POST /api/sessions/new` 建一条空闲会话 →
等它登录完（loading→idle）→ 跳到它的 Debug 页。会话页只有 Debug 一屏
（`DebugWorkbench.tsx`，从旧外壳原样拆出来），区别只是它不再自带左侧会话栏。

**数据边界**：环境读 `GET /api/hosts` 的 `sshs`（真实配置）；**会话树是池的投影**——
`store.sessions` 由 `sessionList`（`GET /api/sessions`）与池事件（`session.added` /
`session.removed`）经 `indexFromList` 派生，**本地不再记"有哪些会话"**：
`tt.sessions.v2` 已作废（启动时清掉），旧的 `pruneSessions` 一并下线。所以 CLI、别的浏览器、
AI 建的会话都会当场出现在树上，服务端没有的条目也不会留在树上。每条会话的**运行时**另存一份
（`store.runtimes[id]`）：`state` / `stop` / `prog` / `module` / `mode`。收到别的会话的事件时
更新的是**它那一份**，单例字段只跟绑定的那条走 —— 这是多实例页面的地基
（`useSessionRuntime(id)` 可直接读）。
面板绑定的那条会话仍是 `sessionId`（`tt.sessionId`），
它由路由写（见 App.tsx 的绑定 effect）：**地址栏说哪条，面板就绑哪条**；池事件**不改绑定**
（绑定只能由人点）。注意路由那条失效判定要等 `sessionsLoaded`（池列过一次）才生效 ——
否则深链接到某条会话时，首帧的空池会把地址栏弹回环境页。

调试视图**只有一条 header**（`DebugHeader.tsx`）：左边是源码页签，最右是三个互相独立的开关 ——
terminal（下方面板）、bug-play（调试面板）、list-tree（大纲，树）。三者可同时激活，所以它们不是
"当前选中哪一个"的互斥高亮，而是"这块面开着没有"的开/关。

右侧那一列里同时放调试面板与大纲，但**不是上下硬分屏**：两者是同一条手风琴里的条目
（`RightPanels` 就是那条手风琴），谁占多少高度由内容与展开状态决定，空间不够时一起收缩、
各自内部滚动。两块都在时"先开的在上、后开的排后面"，用 CSS `order` 表达而不是换 DOM 顺序 ——
换顺序会让手风琴条目**重新挂载**，大纲的折叠集合与监视输入框当场丢。
整列的宽度拖拽（`tt.panelW`）仍是原样。

## 路由：哈希

```
#env/<环境名>/<Tab>             环境页 create / wslogs / wstest
#session/<会话 ID>/<Tab>         会话页 debug
#settings/<分区>
#plugin/<route>                 插件贡献的完整页面（第三方 iframe）
```

环境名编码后进片段（设置里允许中文/空格），解析时解回来。认不出来的片段一律当成"没有目标"，
由外壳落到第一个环境的「创建会话」；一个环境都没有就落到设置页（先配环境）。
会话 ID 用白名单（`isSessionID`）：ID 里带空格/`..`/中文的**丢弃**，不静默截断 ——
这个值会被用户粘给别人，猜错了就会打开另一条会话。

插件路由分两层判：`routing.ts` 只判**语法**（`#plugin/<route>`，小写/数字/连字符）；
“哪个插件提供这个 route”来自 `GET /api/plugins` 的运行时清单（`plugins.ts` 的
`resolvePluginPage`）。语法错 → `plugin-error`；未知/已停用 → `PluginView` 的显式错误页。
这两条都**不**回退到环境页或设置页。插件页面不进 `Pane` 的 keep-alive：切走就卸载 iframe、
销毁消息桥并取消在途请求。

**两条硬约束**（都是有原因的）：

- **路由模块不得被状态容器运行时导入**，且模块顶层不得访问 DOM。
- 原因：状态容器的检查项用裸打包器把它打进 Node 里跑（桩 window/document），
  顶层碰 DOM 会在测试启动前就抛错。所以 DOM 访问全部留在函数体内、由 React effect 调用。

**首跑让一次**：`App.tsx` 的 `hashWroteRef` 在片段已经指着某个目标时**一个字节都不写**
（规范化交给第二次），否则深链接会被默认目标覆盖。设置页那条「分区 → 片段」同步让的是同一件事。
往后每换一次目标/Tab 都写片段（`replaceState`，不用 push：否则浏览器后退要一格一格走遍所有 Tab）。
URL 停止不动同样是错的：点 Tab 切目标时地址栏不跟，刷新就落回旧页。

## 插件页面与消息桥

主 SPA **不静态 import 第三方代码**：插件页面只从 `/plugins/<id>/ui/` 加载进
`sandbox="allow-scripts"` 的 iframe（没有 `allow-same-origin` / 顶层导航 / 弹窗权限）。
每个 iframe 实例由 `pluginBridge.ts` 生成随机的 session + 32 字节 nonce；父页面绑定的是
后端注册表里的真实插件 id 与 route，**不采信 iframe 自报的 id**。

入站消息必须同时满足：`event.source === iframe.contentWindow`、nonce/session 匹配、
类型在 v1 白名单（`host.request` / `rpc.request` / `cancel` / `error`）。未知类型、超限
（> 1 MiB 或 > 5000 行）、重复消息 id 都会被拒绝，并把 `error` 回给 iframe、在页面上留一条
可见提示。两条网络出口都不是 `/api/`：

| 用途 | 父页面请求的路径 | 后端职责 |
|---|---|---|
| Host API 一元调用 | `/plugins/<id>/hostrpc/<service>/<method>` | 换成该插件的实例令牌，转发到 `/hostrpc/` |
| 插件自身服务 | `/plugins/<id>/rpc/<path>` | 只转发到该插件实例（不转发到任意本机端口） |

iframe 的 origin 是不透明的，`postMessage` 的 `targetOrigin` 只能用 `"*"`；认证靠 nonce +
source，不靠 origin 字符串（`pluginProtocol.ts` 顶部有完整说明）。

## 渲染期异常：错误边界

前端有一批「把远端文本解析成界面结构」的地方（变量树、大纲、报文渲染）。解析器出一次未捕获
异常，React 会卸载整棵根 —— 用户看到整页白屏，且没有任何可读原因（实测：一个两万层嵌套的
变量值就能做到）。

两道防线：

- **解析器自己设上限**（`fglparse.ts` 的 `MAX_PARSE_DEPTH`）：到顶就按文本展示。这是正解。
- **`ErrorBoundary`**：根上一层（`main.tsx`）＋ 每个视图/右侧栏/下方面板各一层（`App.tsx`）。
  它不替代修 bug，只保证「一处坏掉」不把整个工作台带走，并把报错原文摆在界面上。

新加组件的渲染期解析要问一句：**这个输入有上限吗**？没有上限的递归就是白屏的入场券。

## 状态：一个容器

全部前端状态在一个容器里（连接、会话、面板显隐、数据、主题、路由目标）。字段按用途分组，
不按组件切分。外壳那两项也在里面：环境清单 `envs`（每次窗口回到前台重读 `/api/hosts`）
与会话树 `sessions`（**由池派生**：`GET /api/sessions` + `session.added/removed` 事件，见上文的数据边界）。

**连接**：与后端的实时通道是一条 WebSocket，**必须带接口前缀** —— 共享层也有同名路径，
不带前缀会落到共享层去。事件到达后进状态容器，视图只读容器。

## 设置页分区：开发资料（`DevDataCard`，住在数据字典里）

设置页有六个分区，路由键与中文名在 `routing.ts` 的 `SETTINGS_SECTIONS` 一处定义
（左树与深链校验共用）。「开发资料」**不是独立分区**（原 `#settings/devdata` 已并入
数据字典，旧深链在 `parseRoute` 里映射到 `data-dict`），它是「数据字典」分区里的一张卡：

| | 数据字典里的材料 | 开发资料那张卡 |
|---|---|---|
| 给谁用 | 查询（读侧） | **model**（原材料） |
| 后端 | `/api/dbsync`、`/api/mirror` | `/api/devdata/*` |
| 粒度 | 整库 / 全量镜像 | 共用资料（规格表 + 模板），**一行一环境** |

卡片本体在 `DevDataCard.tsx`（`SettingsView.tsx` 只加一行渲染 —— 那个文件已经 142 KB，
再往里堆就会变成"找一个字段要先滚 3000 行"）。组件内部：

- **一行一环境**：环境 | 规格表 | 模板 | 占用 | 上次同步 | 动作（同步 / 仅规格表 / 仅模板）；
- 行来自 `GET /api/devdata/envs`（服务端按配置里的环境清单给），**不是**前端拿表单逐个环境去问 ——
  表单里还有没保存成功的环境，逐行问只会得到一串 404；
- 同一行在跑时那一格换成「停止」，进度块（`JobProgress`）落在表格下面，一个环境一条。

按需资料（按程序成套拉取）**不在界面上**：那份材料由 `tt dev open` 拉进任务工作区，
在设置页再摆一个输入框只会让人以为要手工喂料。后端 `/api/devdata/fetch` 仍在（HTTP 面完整）。

轮询：有任务在跑时 800ms 一次 `envs`（与源码镜像/字典同步同频），**跑完即停**；本卡随分区卸载。
"拉完没有"不看前端自己算，看服务端给的 `dict`/`mdl`（syncedAt、表数与文件数）。

## 接口客户端

一个文件管全部 HTTP 调用，分两类：

| 类 | 前缀 | 说明 |
|---|---|---|
| 调试专属（会话、断点、报文日志、WebSocket） | **带** `/debug/api` | 与共享层的同名路径区分开 |
| 共享端点（环境配置、探测、连接测试、安装、镜像、同步） | **不带** | 统一服务在顶层各提供一份 |

> 调试子系统自己也有一个环境配置的只读副本（供它独立运行时装页面用）；统一服务下
> 环境页读写的**必须**是顶层那个。

## 编辑器

两处用到编辑器：源码主编辑器与报文编辑器。**初始化只有一处**，做四件事：

1. **按语言路由 worker**（JSON 模型必须用真正的 JSON worker，否则协议错）；
2. 强制走本地包，**不走 CDN**；
3. 注册 4GL 语言（高亮定义移植自上游，只发注释/字符串/关键字三类 token）；
4. 定义明暗两套主题。

源码编辑器是**单实例 + Monaco 模型复用**（切文件不重建编辑器）。报文编辑器与它共用同一套主题。

## 4GL 语言工具是纯的

词法、大纲、解析、路径、悬停这几个模块**不依赖编辑器组件**，是纯数据与纯函数 ——
所以它们能在 Node 里被直接加载并检查。这是前端检查项能存在的前提，
也是"改一处要同步另一处"的地方（同一套夹具在 Go 侧还有一份对拍）。

## 主题

**只有"解析后的明暗"是渲染依据**：页面根节点的 class 与编辑器主题都跟它走。
"用户选了什么"只用于设置页的选中态与持久化 —— 跟随系统时，系统主题变化会让明暗变，
但用户的选择没变。

## 文件一览

| 类别 | 文件 |
|---|---|
| 外壳与布局 | `App.tsx`、`main.tsx`、`Shell.tsx`、`Sidebar.tsx`、`EnvView.tsx`、`SessionView.tsx`、`DebugWorkbench.tsx`、`ErrorBoundary.tsx`、`StatusBar.tsx` |
| 调试区 | `Toolbar.tsx`、`DebugHeader.tsx`、`SourceView.tsx` |
| 视图 | `SettingsView.tsx`、`PluginsSettings.tsx`、`WsLogView.tsx`、`WsTestView.tsx` |
| 查询控件 | `LookupField.tsx`（开窗字段/按钮）、`QueryTableDialog.tsx`（`FilterTable` + 弹窗）、`ServiceNamePicker.tsx`（服务编号查询） |
| 面板 | `Panels.tsx`、`OutlinePanel.tsx`、`VarTreeUi.tsx` |
| 编辑器 | `monacoSetup.ts`、`PayloadEditor.tsx` |
| 4GL 语言工具 | `fglTokens.ts`、`fgloutline.ts`、`fglparse.ts`、`fglPath.ts`、`fglHover.tsx` |
| 数据与状态 | `api.ts`、`store.ts`、`routing.ts`、`clipboard.ts` |
| 插件页面 | `PluginView.tsx`、`plugins.ts`（描述符/菜单/拒绝清单）、`pluginBridge.ts`（消息桥）、`pluginProtocol.ts`（v1 协议类型） |
| 插件管理 | `PluginsSettings.tsx`（设置页分区：列表/授权启停/自检/日志）、`pluginAdmin.ts`（管理视图的纯逻辑） |
| 样式 | `index.css`（调试视图专属样式 + 外壳的 DSH 配色作用域；主题与基元在共享层） |

`SessionPanel.tsx` 是旧外壳的会话栏（连环境 / 重启 / 结束），新外壳没有挂它：
会话入口已经挪到左侧树，真会话接入是下一阶段的事。

## 判据

```bash
cd web && npm run check:app     # 词法 / 大纲 / 状态容器 / 进度 / 插件桥
cd web && npm run build         # 类型检查 + 打包
```

## 改动影响面

| 改什么 | 会波及 |
|---|---|
| 状态容器的形状 | 全站视图；它同时被 Node 侧的检查项加载，**顶层不能碰 DOM**。容器里删字段/删联合成员（如侧栏 sheet 去掉 `session`）时，`store.test.mjs` 用 `setState` 灌的部分状态不会有编译期保护 —— 靠 `npm run build` 的 `tsc --noEmit` 找调用点 |
| 路由键 | 深链接与设置页分区；键只有一份定义，别在别处再列一遍。新增分区（如 `devdata`）要同时改 `SETTINGS_SECTIONS`、`SettingsView` 的渲染行与 `plugins.test.mjs` 的深链断言 |
| 插件消息协议 | `pluginProtocol.ts` 的字段与 `pluginBridge.ts` 的校验是一对；改字段要同时改 `scripts/plugins.test.mjs`，并升 `BRIDGE_VERSION`（只有改语义/删字段才升，加可选字段留在 v1） |
| 插件桥路径 | `/plugins/<id>/hostrpc/…` 与 `/plugins/<id>/rpc/…` 由后端转发；桥不经过 `/api/`，`DENIED_ADMIN_PATHS` 是必须保持的拒绝清单 |
| 外壳的 Tab 键（`EnvTab` / `SessionTab`） | 路由的解析与生成、环境页/会话页、`routeView` 要一起改；键只有 `routing.ts` 一份定义 |
| 左树的数据形状（`EnvBrief` / `SessionItem`） | `Sidebar` / `EnvView` / `SessionView` / store。`SessionItem` 是 `SessionBrief` 的投影（`indexFromList`）：`id` 是**服务端句柄**；改形状等于改树、绑定、结束会话那一路 |
| 外壳的配色 | `index.css` 的 `.dark .dsh-shell` 一处覆盖；搬进来的旧画面也读同一套语义 token，别在组件里再写死颜色 |
| 往片段里写东西的地方 | 首跑必须让深链接一次（见「路由：哈希」），否则深链接全废且不报错 |
| 接口客户端的前缀 | 打错前缀会让请求落到同名但不同的端点上（表现是"数据不对"而不是报错） |
| 4GL 语言工具 | Go 侧有同一套夹具在对拍，两边要保持一致 |
| 编辑器初始化 | 两处编辑器共用它；在这里加东西要注意"必须在任何编辑器挂载前执行" |

## 细节去哪

- 设计系统与主题 token → [../../shared/README.md](../../shared/README.md)
- 构建配置与脚本 → [../README.md](../README.md)
- 后端接口面 → [../../../internal/web/README.md](../../../internal/web/README.md)
