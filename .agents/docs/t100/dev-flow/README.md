# T100 开发流程中的六件公共素材 —— 调研与说明

> 定位：`.agents/docs/t100/dev-flow/`。这是**调研文档 + 原始代码镜像**，不是可执行工程，不参与构建。
> 采集环境：`福联测试tst`（`172.16.67.20`，`$TOP=/u1/toptst`，v3.1.06），采集时间 2026-12-11，只读。
> 50 份源码的大小与 SHA-256 见 [MANIFEST.tsv](MANIFEST.tsv)，逐个文件的作用见 [FILE-INDEX.md](FILE-INDEX.md)。

## 一句话结论

T100 里很多开发任务在"写程序"之前，要先在环境里**备料**：表结构（r.t）、开窗（r.q）、校验带值（r.v）、消息码（azzi920）、系统分类码（azzi600）、应用分类（azzi650）。这六件都是**环境级资料**，不是代码文件；程序只是引用它们的编号。本目录把六支工具的源码、底表字典、运行时消费 API 和它们在开发流程里的位置讲清楚。

## 六件素材速查

| 素材 | 程序 | 别名/入口 | 主档表 | 产出 | 程序里怎么消费 | CLI |
|---|---|---|---|---|---|---|
| 表结构 | `adzi140`（22 个 `sadzi140_*` 模块） | `r.t` → `r.r adzi140`；设计器「常用工具」 | `dzea_t`/`dzeb_t`/`dzec_t`/`dzed_t` 等 `DZE*` | 真实 DDL + `.sch`/`.tbl`/`tables.xml`/`AlterTableList.xml` | `LIKE 表.字段`、`SELECT/INSERT`（表必须先存在） | `tt dict r.t` |
| 开窗 | `adzi210`（生成器 `adzp210`） | `r.q` → `r.r adzi210`；设计器「常用工具」 | `dzca_t`/`dzcb_t`/`dzcc_t`/`dzcf_t`/`dzco_t` | `q_xxx.4gl`+`.4fd` → `.42m`/`.42f`，注册 `gzzn_t(QRY)` | `CALL q_xxx()`，取 `g_qryparam.return1..10` | `tt dict r.q` |
| 校验带值 | `adzi220`（解析器 `adzp223`） | `r.v` → `r.r adzi220` | `dzcd_t`/`dzce_t`/`dzch_t` | 纯资料（不生成代码） | `cl_chk_exist` / `cl_chk_exist_and_ref_val` / `cl_ref_val` | `tt dict r.v` |
| 消息码 | `azzi920` | 设计器「常用工具 → 错误讯息维护作业」 | `gzze_t` | 编号 × 语言别的文案 | `g_errparam.code` + `cl_err()` | `tt dict msg` |
| 系统分类码 SCC | `azzi600` | 设计器「常用工具」 | `gzca_t`/`gzcb_t`/`gzcbl_t` | 枚举字典（值→说明） | `cl_set_combo_scc` / `cl_get_scc_desc` | `tt dict scc` |
| 应用分类 ACC | `azzi650`（渲染 `aooi300/301/310`；注册 `azzi910`） | 设计器「常用工具」（仅标准视图） | `gzaa_t`/`gzac_t`/`gzad_t`；值在 `oocq_t` | 一个"配置出来的小型维护作业" | `cl_set_combo_acc` / `s_azzi650_chk_exist` / `q_oocq002` | `tt dict acc` |

## 依赖关系

```
表/字段（r.t：adzi140）  ← 最前置
   ├── 消息码 azzi920 ───────────────┐
   ├── SCC azzi600 ──────────────────┤
   ├── 开窗 r.q（q_xxx）◄── 表+字段   │
   ├── 校验 r.v（v_xxx）◄── 表+字段+消息
   │                                 │
   └── ACC azzi650 ◄── SCC+r.q+r.v+消息+azzi910
            │
            └── 设计器规格（zoom/check 节点）→ 生成器 → 编译/链接 → 作业注册 → 测试
```

## 文档导航

| 文件 | 内容 |
|---|---|
| [01-开窗设计器-r.q-adzi210.md](01-开窗设计器-r.q-adzi210.md) | SQL 六标签合约、6 张元数据表、生成链、`g_qryparam` 契约、命名规则 |
| [02-校验带值设计器-r.v-adzi220.md](02-校验带值设计器-r.v-adzi220.md) | 三种型态与标签要求、参数/日期型态、`cl_chk_validate` 运行时、生成器映射 |
| [03-错误讯息维护作业-azzi920.md](03-错误讯息维护作业-azzi920.md) | 编号规则全分支、简繁成对、`:EXEPROG`、`cl_err()` 消费生命周期 |
| [04-系统分类码维护作业-azzi600.md](04-系统分类码维护作业-azzi600.md) | SCC 4 的真实区间、使用中=grep 源码、同步工具写 `gzcc_t`、`cl_set_combo_scc` |
| [05-应用分类维护作业-azzi650.md](05-应用分类维护作业-azzi650.md) | ACC 数据模型、20 个参考字段、数据源联动、`aooi300` 渲染、值在 `oocq_t` |
| [06-素材依赖与开发流程.md](06-素材依赖与开发流程.md) | 建料顺序、选型决策树、缺料症状表、最小验收、ACC 3211 实例 |
| [07-表格设计器-r.t-adzi140.md](07-表格设计器-r.t-adzi140.md) | r.t 建表/改表：表名/字段/键/索引规则、表类型与必备字段、执行异动/重建风险、表变更清单 |
| [FILE-INDEX.md](FILE-INDEX.md) | 50 份源码逐个说明（服务器路径 + 作用 + 未镜像清单） |
| [tables/README.md](tables/README.md) | 46 张底表字典摘要（JSON 原样 dump） |
| [examples/](examples/) | 5 份 `tt dict` 实际输出样例 |
| `_facts/` | 三份调研原始记录（azzi920/600/650），未逐条复核，仅供参考 |
| [`../r.t/`](../r.t/README.md) | r.t（adzi140）源码语料：主程序/22 个模块/表单/资源，134 个文件 |

## 采集口径与边界

- **环境**：`福联测试tst`，`$TOP=/u1/toptst`，release `v3.1.06_20250723_wf`（`t100_release` 4 行）。
- **手段**：`tt file get`（SFTP 只读）+ `tt dict r.t/scc/msg/r.q/r.v/acc` + `tt db sql`（只读 SELECT）。服务器上未落任何文件。
- **源码 vs 运行**：本目录只镜像**源码**（`.4gl`、`.4fd`、`.42s`、`.4tm`、`.inc`），不镜像 `.42f/.42m/.42r` 等编译物；表结构用 `tt dict r.t --full` 的 JSON 代替 DDL。
- **没做的事**：没有在设计器里真机建一笔素材来验证交互，所有"操作步骤"来自源码分支与 42s/4fd 标签；不确定的点在各文档末尾单列。
- **行号**：所有 `file:line` 相对本目录镜像文件；与服务器逐字节一致（SHA-256 见 MANIFEST）。
- **设计器侧代码不重复下载**：菜单入口/命令绑定等 C# 证据直接引用仓库已有的 `../designer-src/`（只读参考），本目录只镜像服务器端 4GL/表单/字符串表。
- **r.t 源码不重复镜像**：表设计器语料已在 `../r.t/`（134 个文件，含 `adzi140.4gl` 与 22 个模块），本目录只补 `tables/` 元数据字典与 [07](07-表格设计器-r.t-adzi140.md) 的说明。

## 关键结论（十一条）

1. **六件都是环境级资料**，存在该环境 `DS` schema 里，换环境不会自动带过去；上线要在目标环境重建（或搬移）。
2. **表结构最前置**：r.t 把表定义存成 `DZE*` 元数据，再生成/执行 DDL 并重产 `.sch`；表名 4 码 + `_t`，字段小写字母/数字，M/T/B/P/H 有必备共用字段，标准环境 M/T/D/B 还要 30 个 `ud` 自定义字段。
3. **r.q 是代码生成器**：元数据 → `$COM/qry|cqry/4gl/q_xxx.4gl` + `.4fd` → `r.c`/`r.f`/`r.l` → `gzzn_t(QRY)`；`dzca006=Y`（hardcode）会跳过生成。
4. **r.v 不生成代码**：运行时 `cl_chk_validate` 按 `dzcd001+dzcd002` 取 SQL、替换 `argN`/`:变量`、执行、弹 `dzcd004`；型态（1/2/3）决定 `<count>`/`<field>` 标签要求。
5. **消息码是双键（编号+语言别）**：`分类码-NNNNN`、纯数字必须带 `-`、`tree-xxx`/`apse-xxxx`/`fetch`/`!` 特例；中文会自动补另一份（简繁成对）。
6. **`cl_err` 不看 `gzzestus`**：消息"停用"只是维护界面语义；`gzze008=Y` 会强制弹窗，覆盖调用端 `popup=FALSE`。
7. **SCC 的编号区间真实来源是 SCC 4**（`gzcb004/gzcb005`），不是画面提示文字；`c_` 前缀那条规则代码里没有执行。
8. **SCC"使用中"是 grep 源码**（`grep cl_set_combo_scc $ERP/*/4gl`），只拦单头删除；不扫客制目录。
9. **ACC 只定义模型**：azzi650 不写 `oocq_t`、不写 `gzzz_t`；值由 `aooi300/301` 写，作业由 `azzi910` 注册，删 ACC 会连带删注册。
10. **ACC 的 20 个参考字段由位置决定控件种类**（1–5 ButtonEdit、6–10 Edit、11–15 CheckBox、16–18 ComboBox、19–20 DateEdit），且 `aooi300` 只对前 6 个位置做开窗派发。
11. **缺料有固定症状**：表/字段缺失 → SQL 或 `LIKE` 编译失败；消息缺失 → `Error:原始訊息 … 暫時無法從 azzi920 查出`；SCC 停用 → 下拉空数组；r.v 缺失 → 生成器 `adz-01116/01117` 自动降级；ACC 无值 → `sub-00294/00295`。

## 怎么用

- **顾问/开发**：读本 README → 对应工具文档（01–07）→ 06 的建料顺序与验收清单；改表先看 07。
- **Agent**：先 `tt dict scc/msg/r.q/r.v/acc` 查现状（06 §3 第 0 步），再按症状表排错；不要凭记忆编开窗码/消息码；表变更只能让用户在 r.t 做。
- **排错**：直接跳 [06 §5 缺料症状对照表](06-素材依赖与开发流程.md#5-缺料症状对照表排错先看这张)。
