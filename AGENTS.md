# AGENTS.md

TT 是用于开发鼎捷数智旗下的大型 ERP 系统（T100）所构建的开发工具。
**TT Desktop 是唯一受支持的产品入口**；桌面版内置 `tt` CLI，供内置命令、技能、插件命令和 Agent 使用。

## 项目结构

```
TT/
├─ AGENTS.md            仓库说明（AI/协作者必读）
├─ Makefile             必跑命令的快捷方式（make = build + test；深档目标自带副本闸门）
├─ config.example.json  配置文件样例（字段说明入口之一）
├─ VERSION              版本号唯一出处（打包脚本读它，make version-check 对照 web/desktop）
├─ build_payload.bat    Desktop 共享载荷（x64）：前端 + Go 二进制 + skills/ + 引擎 + 设计器
├─ build_desktop.bat    唯一发行入口（x64）：Desktop 安装包 + 免安装 zip
│
├─ .agents/             项目 Agent 技能与说明（不随发行包装到用户目录）
│  ├─ docs/             协作者共享文档
│  │  ├─ architecture/  命令树架构图（commands.html + 生成脚本）
│  │  └─ t100/          T100 参考资料：codegen（设计→生成流水线）+ dev-flow（素材与画面 tzs）+ designer-src（设计器反编译源码，只读）+ r.t（表设计器 adzi140 语料）
│  └─ skills/           项目内技能
│     ├─ tt-pj-add-cli/ 新增 CLI 命令的设计指南
│     ├─ tt-pj-frontend/ 前端开发约定（画面文案只讲功能）
│     ├─ tt-pj-git/     分支 / 提交 / PR 规范
│     ├─ tt-pj-plan/    计划文件规范（plan + tasks 两份）
│     └─ tt-pj-test/    真机集成测试与链路验证指南
│
├─ internal/            Go 后端全部实现
│  ├─ cli/              cobra 命令树装配处：各能力线 + 共用命令；唯一的接线处
│  │  ├─ at/            --at 文法、作用域与 --at-list 契约
│  │  ├─ common/        命令组间共享上下文（全局开关、MetaProvider、WebFS；叶子包防成环）
│  │  ├─ db/            tt db 命令组（sql 只读 SQL / ping 本机连库 / probe 服务器连库）
│  │  ├─ debug/         调试命令组门面（fgldb 那条线）
│  │  ├─ dev/           tt dev 命令组（tzc/tzs 两条线，目录即分层）
│  │  │  ├─ common/     两条线共用脚手架：错误信封、稳定紧凑 JSON、参数重排、身份后缀
│  │  │  ├─ tzc/        .tzc 代码包线：八个动词 + uuid 小工具 + 31 项对抗自检 + Verbs() 接线清单
│  │  │  └─ tzs/        .tzs 表单包线：cmdTzs 分发、引擎定位、manifest、detail 渲染
│  │  ├─ dict/          字典命令组：表/字段/校验/开窗/消息/参数/ACC 查询
│  │  ├─ file/          tt file 命令组：只读 SFTP 与离线镜像
│  │  ├─ interfacecmd/  tt interface 命令组：.42f + .42s → 页面/字段/中文标签
│  │  ├─ outline/       tt outline 命令：.4gl → 函数/UI 块树
│  │  └─ session/       tt session 命令组：建/列/看/改 ENT/结束/收掉/透传/起作业
│  ├─ config/           统一配置层：位置解析、唯一写入口 Edit、原子写、打码、缓存清单
│  ├─ connsvc/          进出库/SSH 的唯一连接服务：会话所有权、只读分裂、审计、Host API 的实现
│  ├─ dbconfig/         配置里“库”那一节的连接模型
│  ├─ debug/            调试子系统：会话管理、断点存档、源码镜像 srccache、执行日志、企业快照
│  ├─ debugclient/      调试面 REST 唯一客户端（cli/debug 与 cli/session 共用；码/候选/信封）
│  ├─ designer/         从设计器 sites.xml 只读导入环境站点
│  ├─ dict/             字典子系统
│  │  ├─ db/            本地 SQLite 查询与 ACC 元模型/值查询
│  │  ├─ dbsync/        表与数据族同步（含 ACC 定义族）
│  │  ├─ live/          远程 ERP 直查（Oracle/金仓）
│  │  └─ server/        Web 字典接口
│  ├─ dev/              .tzc/.tzs 设计器包管线（纯管线，无命令层）
│  │  ├─ fence/         围栏协议：渲染/解析/字节级写回编辑
│  │  ├─ verify/        三道闸门 + 不变量 I1–I15
│  │  ├─ store/         工作区落盘：manifest、基线、原子写、锁
│  │  ├─ tzs/           .tzs 引擎客户端：管道协议、manifest、doctor
│  │  ├─ split/         写回计划与源码拆分
│  │  ├─ tapfile/       TAP 文件格式
│  │  ├─ tglfile/       TGL 文件格式
│  │  ├─ fgl/           FGL 语法/块/大纲处理
│  │  ├─ model/         包模型与稳定 JSON
│  │  ├─ pkgfile/       .tzc/.tzs 包格式
│  │  ├─ synth/         合成测试包
│  │  └─ testutil/      管线测试夹具
│  │  └─ shapes/        内置形状库（business/controls/icons/raw）
│  ├─ entdir/           企业目录（ENT→账号）快照、指纹、新鲜期（debug 与 dict 共用）
│  ├─ envmove/          环境改名的落点迁移（字典库/快照/镜像）与失败回滚（CLI 与 Web 共用）
│  ├─ erpdb/            客户端直连库封装（Oracle / 金仓，一个接口两个实现）
│  ├─ fetch/            取字节的唯一原语：带重试的 GET/下载、大小与 SHA-256 校验（tt 自更新与插件更新共用）
│  ├─ form42f/          .42f 编译表单解析：字段表 + 页面布局（纯函数，零 IO）
│  ├─ host/             唯一 SSH/远程服务器能力层（连接、登录、服务器侧只读探测）
│  ├─ hostrpc/          Host API 的 ConnectRPC handler：Bearer 实例令牌认证、Host/Origin 守卫、proto ↔ connsvc
│  ├─ localauth/        Desktop/CLI 本地后端访问令牌：随机生成、Cookie/Bearer 校验、拒绝匿名访问
│  ├─ output/           唯一输出出口（紧凑 JSON / CSV / 表格）
│  ├─ pathinstall/      用户 PATH（HKCU）增删，永不碰系统 PATH
│  ├─ plugin/           插件运行时：严格清单、注册表（锁/备份）、安装与升级回滚、supervisor、CLI 转发、页面与 RPC 代理、skills 期望态
│  ├─ safesql/          只读 SQL 文本层防线（远端查询入口用）
│  ├─ screen/           .42f 布局 + .42s 标签 → 前端画面模型
│  ├─ session/          会话身份规则（序号分配、世代号），不 import 调试线
│  ├─ skill/            技能（官方 + 第三方登记 + 五平台分发，项目/全局）：frontmatter 校验、冲突、assets 指针、清单、覆盖/删除
│  ├─ sshtun/           SSH 端口转发隧道（本地监听 → 远端 host:port）
│  ├─ str42s/           .42s 编译字符串表解析（纯函数，零 IO）
│  ├─ target/           调试目标解析与候选信封
│  ├─ testenv/          本机测试环境解析（config.local.json + 环境变量，不带 testing）
│  ├─ testkit/          测试助手（stdout 捕获、吞输出、跳过台账、单源检查）
│  ├─ update/           tt 自身更新：查新版/下载校验/交棒给脱离进程（不自动更新）
│  ├─ web/              Desktop 私有本地后端：REST + WebSocket + 受令牌保护的 SPA，挂载调试/字典子系统
│  └─ winproc/          起/判/杀不随本进程死的子进程（Windows）
│
├─ web/                 TT Desktop 内部渲染层（npm workspaces 根；无浏览器版入口）
│  ├─ app/              唯一 workspace 成员：React + vite 调试工作台/设置页
│  │  ├─ src/           页面、组件、状态与 API 客户端
│  │  └─ scripts/       前端语料/校验脚本（含 fgl-fixtures）
│  ├─ shared/           共享主题与设计系统（被 @source 扫描，改动要谨慎）
│  └─ dist/             构建产物，被 Go 嵌入（.gitkeep 是承重墙）
│
├─ desktop/             TT Desktop（Electron 壳）：只做窗口/单实例/收尾，业务全在 Go
│  ├─ src/              main 进程、serve 契约（等就绪/判所有权/收尾）、失败页、preload
│  ├─ installer/        Inno Setup 安装包定义（tt-desktop.iss）
│  ├─ scripts/          dev 启动器 + 语法闸门
│  ├─ test/             node --test（纯 Node，不启 Electron）
│  └─ payload/          打包时从 .tmp-build\tt-desktop-payload 拷入（不入库）
│
├─ engine/              .tzs 表单引擎（C#，csc.exe 单独构建，只在改 engine/ 时重编）
│  ├─ src/              引擎 C# 源码（tzs-server）
│  │  └─ Designer/Fns/  设计器函数/组件操作面（读、校验、语义、会话）
│  ├─ designer/         设计器 28 个程序集（≈10.5MB，有意入库，保证全网同版）
│  ├─ out/              构建产物 + 探测程序（不进发行包、不能落 dist/ 下）
│  └─ test/             引擎测试
│
├─ installer/           Desktop 安装包共用中文文案（zh-CN-messages.iss）；安装定义在 desktop/installer/
├─ tools/               构建辅助 Go 工具
│  ├─ zip/              跨平台确定性打包（-flat 用于桌面版免安装包）
│  ├─ refplugin/        参考插件（测试夹具）：同一个二进制既是 CLI 又是常驻服务，带可控故障开关
│  └─ tzsmini/          从语料构建 tzs-mini 夹具
├─ testdata/            测试语料
│  ├─ tzs-mini/         3.2MB 筛小标准件工作区
│  ├─ fgl-fixtures/     FGL 解析/写回夹具
│  ├─ plugins/          插件夹具：reference（可构建的最小示例）+ variants（故意装不上的三个变体）
└─ skills/              对外技能手册（评测中执行者唯一能读的东西）
   ├─ tt-dev/           任务工作区 + .tzc 代码包（唯一开发技能）
   ├─ tt-dev-excel/     T100 Excel 导入/导出客制（azzp661py + 进度条 + 检核回传）
   ├─ tt-dev-fr/        T100 帆软报表（FR）：需求分析、素材与配置引导、4GL 取值代码
   ├─ tt-dev-flow/      开发素材评估：待用户预建的表/开窗/校验/消息/SCC/ACC 清单 + 画面（tzs）设计建议
   ├─ tt-erp-architecture/  T100 整体架构与代码地图
   ├─ tt-erp-debug/     T100 作业调试
   └─ tt-erp-read/      T100 代码阅读（含 SCC/ACC 识别）
```

## 开发命令

所有开发过程中用到的命令由[Makefile](Makefile)统一管理
