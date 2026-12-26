# 原始代码索引（dev-flow）

本目录的 `server/` 是**服务器绝对路径的镜像**：镜像根记作 `<环境镜像目录>`，其中 `erp/adz/4gl/adzi210.4gl` 对应服务器上的
`<SERVER_TOP>/erp/adz/4gl/adzi210.4gl`。为脱敏，不复现现场值；逐文件大小与 SHA-256 见 [MANIFEST.tsv](MANIFEST.tsv)（50 份）。
表设计器 r.t（adzi140）的源码语料不重复镜像，见 [`../r.t/`](../r.t/README.md)（134 个文件，独立 `MANIFEST.tsv`）。

> [MANIFEST.tsv](MANIFEST.tsv) 的 `local_path` 使用 `<环境镜像目录>` 占位符，`remote_path` 使用 `<SERVER_TOP>` 占位符；`bytes` 与 `sha256` 均为脱敏后当前快照的值。

## 采集说明

> 为脱敏，不复现现场值；环境名、主机地址、账号与机器路径均以下列占位符表示。

| 项 | 值 |
|---|---|
| 环境 | `<测试环境>`（tt 配置名）→ `<SSH_HOST>:22`，账号 `<账号>` |
| ZONE / `$TOP` | `<ZONE>` / `<SERVER_TOP>`（`utl/bin` 与 `erp/cfg` 同层；`tt env list` 的 `dbAddress=<DB_HOST>:1521/<ZONE>`） |
| 版本 | `t100_release` = `v3.1.06_20230526` / `v3.1.06_20240123_wf` / `v3.1.06_20240520_wf` / `v3.1.06_20250723_wf` |
| 采集时间 | 2026-12-11 |
| 采集方式 | `tt file get`（SFTP，只读）；**未在服务器上写任何文件** |
| 校验 | 下载时逐个算 SHA-256；本轮脱敏后已按当前快照重算受影响条目 |
| 脱敏 | 文档、JSON 元数据、MANIFEST 路径与源码快照中的现场值/个人标识已用占位符；`server/` 仅替换注释与字面量（个别内部符号名例外，见下），业务表/字段、代码结构与行号保持不变；哈希已重算 |
| 字符集 | 已脱敏，不再与服务器逐字节一致（`.42s` 是编译字符串表，二进制） |

> 例外：为避免改动程序符号或造成引用断链，`azzi920` 中含历史人员代号的函数名、变量名及菜单标识未重命名；关联的账号字面量、日志文件名与注释已脱敏。

## 目录

```text
dev-flow/
├─ README.md                 总览与导航
├─ 01-开窗设计器-r.q-adzi210.md
├─ 02-校验带值设计器-r.v-adzi220.md
├─ 03-错误讯息维护作业-azzi920.md
├─ 04-系统分类码维护作业-azzi600.md
├─ 05-应用分类维护作业-azzi650.md
├─ 06-素材依赖与开发流程.md
├─ 07-表格设计器-r.t-adzi140.md
├─ 08-画面设计器-tzs与蓝图.md
├─ FILE-INDEX.md             本文
├─ MANIFEST.tsv              50 个镜像文件的大小 + SHA-256
├─ server/…                   源码镜像（镜像根以 `<环境镜像目录>` 表示；50 份；r.t 语料见 ../r.t/）
├─ tables/                   46 张底表的数据字典 dump（JSON）+ README
├─ examples/                 5 份 tt dict 输出样例（元数据已脱敏）
└─ _facts/                   三份调研原始记录（azzi920/600/650，未逐条复核，仅供参考）
```

## 一、开窗设计器 r.q（adzi210）

| 文件 | 服务器路径 | 作用 |
|---|---|---|
| `erp/adz/4gl/adzi210.4gl` | 同 | **主程序**（8017 行）：开窗设计器 UI、编号检核、存盘、重产/整批重产、标准↔客制 |
| `erp/adz/4gl/adzi210_01.4gl` | 同 | 子画面：**开窗带出数据设置**（`dzcf_t`） |
| `erp/adz/4gl/adzi210_02.4gl` | 同 | 子画面：**模糊查询设置**（`dzco_t`） |
| `erp/adz/4gl/adzi210.4fd` | 同（注意在 `4gl/` 而不是 `4fd/`） | 主画面定义 |
| `erp/adz/42s/zh_CN/adzi210.42s` | 同 | 主画面中文标签（编译字符串表） |
| `erp/adz/42s/zh_CN/adzi210_01.42s` | 同 | 带出数据设置标签 |
| `erp/adz/42s/zh_CN/adzi210_02.42s` | 同 | 模糊查询标签 |
| `erp/adz/4gl/sadzp210_4fd.4gl` | 同 | 生成编排：`sadzp210_generate_qry`、4fd 生成、`gzzn_t` 注册 |
| `erp/adz/4gl/adzp210.4gl` | 同 | **真正的 q_xxx 4gl 生成器**（模板 `$COM/mdl/qry_template.4gl`） |
| `erp/adz/4gl/adzp213.4gl` | 同 | 「依据 SQL 产生开窗设置数据」解析器（2025-06 新增） |

## 二、校验带值设计器 r.v（adzi220）

| 文件 | 服务器路径 | 作用 |
|---|---|---|
| `erp/adz/4gl/adzi220.4gl` | 同 | **主程序**（5547 行）：校验定义 UI、编号检核、SQL 标签检查、存盘 |
| `erp/adz/4fd/adzi220.4fd` | 同 | 主画面定义 |
| `erp/adz/42s/zh_CN/adzi220.42s` | 同 | 中文标签 |
| `erp/adz/4gl/adzp223.4gl` | 同 | 「依据 SQL 产生校验设置数据」解析器（2025-06 新增） |
| `erp/adz/4gl/adzp220.4gl` | 同 | **通用 TDI 导入/导出引擎**（`-WT iexp/iimp/iasm`），可用于表级资料搬移；与 r.q/r.v 定义搬移的关系未证实，仅作参考 |
| `erp/adz/4gl/sadzp220.4gl` | 同 | `adzp220` 的驱动/初始化 |
| `erp/adz/4gl/sadzp220_cnst.inc` | 同 | `adzp220` 常量 |

## 三、错误讯息维护 azzi920

| 文件 | 服务器路径 | 作用 |
|---|---|---|
| `erp/azz/4gl/azzi920.4gl` | 同 | **主程序**（4386 行）：`gzze_t` 维护、编号规则全分支、简繁自动补、取号 |
| `erp/azz/4fd/azzi920.4fd` | 同 | 画面定义 |
| `erp/azz/42s/zh_CN/azzi920.42s` | 同 | 中文标签（含 `:EXEPROG` 说明原文） |
| `erp/azz/4tm/zh_CN/azzi920.4tm` | 同 | 整单/明细操作菜单（错误信息英文翻译、简繁补入） |

## 四、系统分类码 azzi600（SCC）

| 文件 | 服务器路径 | 作用 |
|---|---|---|
| `erp/azz/4gl/azzi600.4gl` | 同 | **主程序**（8421 行）：SCC 单头/分类值/多语言、编号检核、使用中检查（grep 源码）、同步入口 |
| `erp/azz/4gl/azzi600_01.4gl` | 同 | 同步工具：分类值 → `gzcc_t` 状态码设定 |
| `erp/azz/4fd/azzi600.4fd` | 同 | 画面定义 |
| `erp/azz/42s/zh_CN/azzi600.42s` | 同 | 中文标签（含编号区间提示 `lbl_str1`~`lbl_str5`） |
| `erp/azz/42s/zh_CN/azzi600_01.42s` | 同 | 同步工具标签 |
| `erp/azz/4tm/zh_CN/azzi600.4tm` | 同 | 操作菜单（使用中程序清单） |

## 五、应用分类 azzi650（ACC）

| 文件 | 服务器路径 | 作用 |
|---|---|---|
| `erp/azz/4gl/azzi650.4gl` | 同 | **主程序**（17056 行）：ACC 单头、20 个参考字段画面/控制设置、编号、作业注册调用、删除 |
| `erp/azz/4gl/azzi650_01.4gl` | 同 | 子程序：**应用分类码开窗**（多选、写 `oocq_t`） |
| `erp/azz/4fd/azzi650.4fd` | 同 | 6 个页签的画面定义 |
| `erp/azz/42s/zh_CN/azzi650.42s` | 同 | 中文标签（20 个字段的控件后缀、编号区间提示） |
| `erp/azz/42s/zh_CN/azzi650_01.42s` | 同 | 子程序标签（多选/应用分类码/说明） |
| `erp/azz/4tm/zh_CN/azzi650.4tm` | 同 | 操作菜单（应用分类码维护作业 aooi300、作业基本数据设置 azzi910） |

## 六、运行时/消费侧公共库

| 文件 | 服务器路径 | 作用 |
|---|---|---|
| `com/lib/4gl/cl_chk_validate.4gl` | 同 | **r.v 的运行时**：加载 `dzcd_t`/`dzch_t`、替换标签与参数、执行 SQL、带值/判断条件 |
| `com/lib/4gl/cl_chk.4gl` | 同 | `cl_chk_exist` / `cl_chk_exist_and_ref_val` 外壳；`cl_chk_num` / `cl_chk_module` / `cl_chk_industry` 等判定 |
| `com/lib/4gl/cl_ref.4gl` | 同 | `cl_ref_val`（型态 2 带值） |
| `com/lib/4gl/cl_err.4gl` | 同 | **消息码消费主入口**：按 `gzze_t` 取文案、`%n` 替换、popup/类型/建议作业 |
| `com/lib/4gl/cl_set_combo.4gl` | 同 | `cl_set_combo_scc` / `cl_set_combo_scc_part` / `cl_set_combo_acc` |
| `com/lib/4gl/cl_get.4gl` | 同 | `cl_get_scc_desc` / `cl_get_acc_desc` |
| `com/sub/4gl/s_desc.4gl` | 同 | `s_desc_gzcbl004_desc` / `s_desc_get_acc_desc` 等说明带值 |
| `com/sub/4gl/s_azzi650.4gl` | 同 | ACC 存在/启用检查、作业名反查（`aooi300/301/310`） |
| `com/sub/4gl/s_azzi070.4gl` | 同 | `s_azzi070_gen_qry`：q_total（开窗总表）生成/链接 |
| `erp/cfg/top_global.inc` | 同 | `g_errparam` / `g_qryparam` / `g_chkparam` 等全局记录定义 |

## 七、ACC 运行期 / 作业注册程序

| 文件 | 服务器路径 | 作用 |
|---|---|---|
| `erp/aoo/4gl/aooi300.4gl` | 同 | ACC 维护作业（树状）：按 `gzad005` 派发开窗、渲染参考字段、写 `oocq_t` |
| `erp/aoo/4gl/aooi301.4gl` | 同 | ACC 维护作业（单档多栏）：`gzaa003='N'` 时使用 |
| `erp/aoo/4gl/aooi310.4gl` | 同 | 库存管理标签维护作业（`gzzz002` 允许的第三个程序） |
| `erp/azz/4gl/azzi910.4gl` | 同 | 系统可执行作业设定：ACC 的 `gzzz_t` 注册（作业编号、程序、额外参数） |

## 八、生成物样例

| 文件 | 服务器路径 | 作用 |
|---|---|---|
| `com/qry/4gl/q_oocq002.4gl` | 同 | ACC 通用开窗（`arg1` 传 ACC 分类号），数据源 4 的默认开窗 |
| `com/qry/4gl/q_oocq002_3211.4gl` | 同 | ACC 3211 的专用开窗（`q_oocq002` 家族之一），可看 r.q 生成物的形态 |
| `com/qry/4gl/q_azzi650.4gl` | 同 | 按名派发开窗的入口（`q_azzi650('<开窗码>')`），ACC 数据源 2 用 |

## 九、表设计器 r.t（adzi140，外部语料）

r.t 的完整语料在 [`../r.t/`](../r.t/README.md)（134 个文件、独立 `MANIFEST.tsv`），本文不重复镜像。分组：

| 目录 | 内容 |
|---|---|
| `../r.t/program/` | `adzi140.4gl`（9,940 行）+ 22 个 `sadzi140_*` 模块 + 3 个 include |
| `../r.t/forms/` | 14 个 `.4fd`（主画面/差异/索引/键值/版本/ALM 等） |
| `../r.t/launcher/` | `topalias`（`r.t` 定义）、`r.r`、`r.c/r.f/r.l/r.s` 等工具脚本 |
| `../r.t/resources/` | 4tm/4tb/4ad/4st/per/str（菜单、工具栏、样式、布局、中文串） |
| `../r.t/deps/` | 公共 include（`sadzp000/200_*`、`top_global.inc`） |
| `../r.t/MANIFEST.tsv` | 134 份文件的服务器路径/大小/SHA-256 |

本文新增的 r.t 元数据表字典：`tables/dzea_t.json`、`dzeb_t.json`、`dzebl_t.json`、`dzec_t.json`、`dzed_t.json`、`dzej_t.json`、`dzek_t.json`、`dzekl_t.json`。

## 十、画面设计 tzs（外部语料，08 的证据）

画面这条线不在本目录镜像：`.tsd`/`.4fd` 是客户环境里的设计包内容，生成链与设计器代码仓库里已有更合适的存放处。08 引用的是：

| 位置 | 内容 | 用途 |
|---|---|---|
| [`../codegen/ARCHITECTURE.md`](../codegen/ARCHITECTURE.md) | 判型、表关联求解、模板展开、字段三种身份 | 08 §3 的三条杠杆 |
| [`../codegen/diagrams/fk-vs-upper.html`](../codegen/diagrams/fk-vs-upper.html) | FK vs 三层二显的分工、等价写法、半填后果 | 08 §5 表关系建议 |
| [`../codegen/diagrams/case-aqct300-4levels.html`](../codegen/diagrams/case-aqct300-4levels.html) | 四层结构（层级↔表↔页签↔数组↔组号） | 08 §9 页签层级 |
| [`../designer-src/`](../designer-src/README.md) | `SpecPropertyEditor`（属性面板）、`TBLModifyBox`（三层二显）、`AddComponetsUndoRedoCommand`（拖字段带出 `col_attr`）、`langs/zh-cn.xaml`（控件/属性中文名） | 08 §4/§6 |
| [`../../../../testdata/tzs-mini/`](../../../../testdata/tzs-mini/README.md) | 三份真实 `.tzs` 夹具（`aapp320`/`aapt300`/`cpmp530`） | 08 的 `<table>`/`<field>`/`<sr>` 实测样本 |
| `internal/dev/tzs/`、`engine/src/Designer/Fns/` | tzs 引擎动词（`describe_kind`/`set_table_association`/`add_widget`…）与规格模型 | 08 §8 只读评估的边界 |

## 未镜像（有意排除）

| 内容 | 原因 |
|---|---|
| `erp/*/42f/*.42f`（编译画面） | 与 4fd 重复；`42s` 已够取中文标签 |
| `erp/*/per/`、`dzx/`、`str/` | 设计器工程文件/中间产物，对"素材怎么用"无增益 |
| `$COM/mdl/qry_template.4gl` / `qry_template.4fd` | 服务器未镜像该目录（r.q 模板），生成器逻辑已从 `adzp210.4gl` 读到 |
| `azzp000.42r`（通用启动器） | 只有二进制，无源码 |
| 表 DDL / `.sch` | 用 `tables/*.json`（`tt dict r.t --full`）代替 |
| 业务程序 `erp/*/4gl/*.4gl` | 不在本任务范围 |

## 与其它 T100 语料的关系

| 目录 | 关系 |
|---|---|
| `../codegen/` | 设计→生成的流水线；本文档的 r.q/r.v/SCC/表 是它的**输入素材**，08 讲它怎么被画面消费 |
| `../r.t/` | 表设计器 adzi140；本目录的素材都以表为基础 |
| `../env/` | 登录/ENT/库连接；`$TOP=<SERVER_TOP>` 的判定依据之一 |
| `../designer-src/` | 设计器反编译源；本目录引用其 `MenuCommands.cs` 与 `MasterDetailView.xaml.cs` 作为入口证据 |
