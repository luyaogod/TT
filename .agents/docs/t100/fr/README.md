# T100 FR 报表元件：开发框架与生成链路

> 调研对象：报表元件设计器 `adzp188` 的 **FR 报表** 类型  
> 现场：某客户环境 · ENT `<ENT>` · Oracle `<DB_INSTANCE>`  
> 样例：`cisr001_f01(c).tzc`（晶圆对账单打印；本地路径已脱敏）  
> 日期：2026-12-25

> 脱敏说明：文中的“某客户环境”以及 `<ENT>`、`<DB_INSTANCE>`、`<FR_ORIGIN>`、`<ZONE>`、`<环境配置>`、`<客户工作区>` 等均为脱敏表述或占位符，不代表真实值；复跑命令前请替换为实际环境值。`<ZONE>` 为 FineReport 的 zone/环境前缀，真实值由环境决定。仓库内 evidence 保留原文以维持哈希一致。

本文把 T100 侧的规格、代码生成、运行时取数，与 FineReport 侧的模板、数据集、模板注册串成一条线。所有实机结论均来自只读查询或读取；文中的“实测”与“源码/推断”分开标注。没有运行生成，也没有改任何模板或业务数据。

## 1. 结论先行

1. **FR 报表不是“T100 直接生成一整张帆软报表”。** 它分成两段：
   - **T100 段**：`azzi901` 注册 `_f01` 报表元件 → `adzp188` 维护规格 → 生成 BDL 数据准备程序（`.tgl` + `.tap` → `.4gl`）；“生成报表样板”时还会生成一个初始 `.cpt`。
   - **FineReport 段**：在 FineReport 设计器里连接报表服务器，实际调整 `.cpt` 的版式、公式、合计、样式、动态区域。CPT 内自带 FineReport 数据集，而数据来自 T100 的临时表。`azzi360` 只维护运行时的模板登记（`gzis_t` 等），不生成代码，也不复制 `.cpt`。
2. **`adzp188` 中的规格是“初稿模型”，不一定是运行时的最终 SQL。** 本例的最终 SQL、JOIN、过滤条件都由 `.tap` 加点的有效内容覆盖过；只看 `adzp188` 的字段/链接页签会看不懂实际取数。检查最终程序必须看 `.4gl`/`.tap`。
3. **输出边界不同**：
   - 代码包 `.tzc` 只含 `*.4gl`、`*.tap`、`*.tgl`、`ver`，不含 `.cpt`，也不含 `.tab`。
   - `.cpt` 是另一条生命周期：存放在 FineReport 的 `reportlets/<ZONE>/<模块>/<语言>/<报表元件>.cpt`，和 T100 源码应分别备份、分别发布。
4. **运行时靠 `fr_sessionid + fr_timestamp` 把 ERP 与 FineReport 接起来。** 报表元件把结果写入 `DSREPT.CISR001_F01_T`，每行前两列是本次会话标识与时间戳；CPT 的数据集按这两个参数过滤临时表。
5. **样例当前有一个必须先知道的风险**：实库 `dzgh_t` 中 `cisr001_f01` 的版式明细是 **0 行**。而 `sadzp188_gencpt` 生成列标题、`DSColumn` 数据格依赖 `dzgh_t`。如果现在点“生成报表样板”，生成的模板很可能是没有明细列的初始框架，并覆盖已经人工设计好的 CPT（只保留一层 `.bak`）。**先备份 CPT，确认 `dzgh_t` 后再重产。**

## 2. 现场基线

### 2.1 元件与程序登记

| 项目 | 实测值 | 含义 |
|---|---|---|
| 报表元件 | `cisr001_f01` | 本次样例 |
| 归属模块 | `CIS` | 客制销售/发票相关模块 |
| `gzde_t` 规格类别/程序类别 | `gzde003=X`、`gzde005=X` | 报表元件类 |
| `gzde_t` 程序生成类型 | **`gzde006=3`** | FR 直存暂存档样板；这是进入 FR 分支的开关 |
| `gzde_t` 客制/行业 | `gzde008=c`、`gzde009=sd` | 客制、标准行业 |
| `gzde_t` 状态 | `Y` | 有效 |
| `dzga_t` 报表工具/报表类型 | `dzga003=3`、`dzga004=2` | FR 报表、明细报表（对应 `adzp188` 的 FR 分支） |
| `dzga_t` 版次/客制 | `dzga002=1`、`dzga006=c` | 当前规格版次为 1 |

现网 `gzde_t` 共有 **79** 个 `gzde006=3` 的程序，全部满足 `gzde003=X`、`gzde005=X`，程序名均以 `_fNN` 结尾；其中标准 47 个、客制 32 个。**FR 的命名后缀是 `_f01/_f02/...`，不要套用 GR 的 `_g01`。**

### 2.2 adzp188 规格事实

规格表字典名称与实测条数：

| 表 | 字典说明 | 本例条数 | 本例要点 |
|---|---|---:|---|
| `dzga_t` | 报表元件设计主档 | 1 | 版次 1，工具 3=FR，类型 2=明细，客制 `c` |
| `dzgc_t` | 字段选择明细 | **27** | 27 个字段全部 `dzgc005=1`（Both）、`dzgc006=N`（非自订字段） |
| `dzgi_t` | 数据模型数据表清单 | **10** | `isaf_t,isag_t,isacl_t,ooibl_t,pmaal_t,xmdk_t,xmda_t,pmdl_t,ooag_t,xmdc_t` |
| `dzgj_t` | 参数清单 | **1** | `tm.wc`，类型参考 `0`（STRING），说明 `where condition` |
| `dzgg_t` | 样板单头档（原为 GR） | 1 | 纵向、边距等初始设置（纸张名称字段为空）；**不是** `gencpt` 取列标题的来源 |
| `dzgh_t` | 样板明细档（原为 GR） | **0** | 当前没有单头/单身排版、字段别名行；`gencpt` 会用到它 |
| `dzgd_t` | 自定义字段明细 | 0 | 本例未用 |
| `dzgb_t` | 数据模型 Table 链接明细 | 0 | 本例没有在规格页签保存 JOIN；JOIN 写在 `.tap` |
| `dzgf_t` / `dzge_t` | 过滤 / 排序萃取明细 | 0 / 0 | 本例未用 |

`dzgc_t` 的 27 个字段按序号为：

```text
isafdocno, isaf002, pmaal004, isaf008, isacl004, isaf058, ooibl004,
ooag011, isaf100, isaf010, isaf011, isaf027, isaf029, isaf030, isaf068,
isag009, isag005, isag004, isag017, isag103,
xmdkdocno, xmdkdocdt, xmdadocno, xmdadocdt, pmdldocno, pmdldocdt, xmdcua020
```

它与“无加点时”的 4GL 的 `g_sql`、`g_select` 列顺序完全对应；这证明了 `adzp188` 规格到 4GL 的初始生成关系。但**最终 4GL 已被加点覆盖**，见第 5 节。

### 2.3 运行时模板登记（`azzi360` 的产物）

`gzis_t` 中该元件只有一条模板记录，且 `gzisstus=Y`：

| 字段 | 值 |
|---|---|
| `gzis000` 报表样板 ID | `8A851011-C2B8-42CA-B300-1480A13FC575` |
| `gzis001` 报表元件 | `cisr001_f01` |
| `gzis002` 样板编号/代号 | `cisr001_f01` |
| `gzis003` 客制 | `c` |
| `gzis004` 角色 / `gzis005` 用户 | `default` / `default` |
| `gzis006` 默认样板 | `Y` |
| `gzis011` 报表种类 | `1`（汇整式） |
| `gzis012` 多页签 | `N` |
| `gzisl002` 多语言说明 | `系统标准报表`（`zh_CN`） |

`gzis011=1`（汇整式）有实际作用：`cl_fr_view()` 会在打开浏览器前用 `cl_fr_data_rowcnt()` 统计当前 `fr_sessionid/fr_timestamp` 的行数，为 0 时直接报无数据、不打开报表（`cl_fr.4gl` 第 251–265 行）。

### 2.4 FineReport 服务端

- 入口：`<FR_ORIGIN>/digiwin/kanban`  
  （`<FR_ORIGIN>` 为已脱敏占位符，代表 FineReport 服务的协议、主机与端口；Web 应用 `digiwin`，Servlet/上下文 `kanban`，与图中远程服务器配置一致）
- 版本（`/system/info`）：**FineReport 11.0.35**，core/report 构建日期 2025-06-27；datasource 模块 version 11.0 / minorVersion 4.2.5
- 登录后只读调用 `/v10/templates/all`：在 3376 个节点中找到模板  
  **`<ZONE>/cis/zh_CN/cisr001_f01.cpt`**（`<ZONE>` 为 zone 前缀占位符，真实值由部署环境决定）
- 只读调用 `/v10/report/template/paras?path=<ZONE>/cis/zh_CN/cisr001_f01.cpt` 返回：

```json
{"data":[
  {"name":"fr_timestamp","type":"String","value":""},
  {"name":"fr_sessionid","type":"String","value":""}
]}
```

- `/view/report?viewlet=<ZONE>/cis/zh_CN/cisr001_f01.cpt` 能加载，返回标题 `cisr001_f01`；用根路径 `cisr001_f01.cpt` 或 `cis/zh_CN/...` 访问则报 `11300004 没有找到模板文件`。**viewlet 逻辑路径必须带 `<ZONE>/` 前缀。**

### 2.5 临时表的实际契约

`DSREPT.CISR001_F01_T` 是**普通 Oracle 表**（`ALL_OBJECTS.OBJECT_TYPE=TABLE`，有效），共 **29 列**，顺序如下：

```text
1  FR_SESSIONID          VARCHAR2(255)
2  FR_TIMESTAMP          TIMESTAMP(0)
3  ISAFDOCNO             VARCHAR2(20)
4  ISAF002               VARCHAR2(10)
5  PMAAL_T_PMAAL004      VARCHAR2(80)
6  ISAF008               VARCHAR2(2)
7  ISACL_T_ISACL004      VARCHAR2(500)
8  ISAF058               VARCHAR2(10)
9  OOIBL_T_OOIBL004      VARCHAR2(500)
10 OOAG_T_OOAG011        VARCHAR2(255)
11 ISAF100               VARCHAR2(10)
12 ISAF010               VARCHAR2(20)
13 ISAF011               VARCHAR2(20)
14 ISAF027               VARCHAR2(255)
15 ISAF029               VARCHAR2(4000)
16 ISAF030               VARCHAR2(20)
17 ISAF068               VARCHAR2(255)
18 ISAG009               VARCHAR2(40)
19 ISAG005               VARCHAR2(10)
20 ISAG004               NUMBER(20,6)
21 ISAG017               VARCHAR2(255)
22 ISAG103               NUMBER(25,6)
23 XMDK_T_XMDKDOCNO     VARCHAR2(20)
24 XMDK_T_XMDKDOCDT     DATE
25 XMDA_T_XMDADOCNO     VARCHAR2(20)
26 XMDA_T_XMDADOCDT     DATE
27 PMDL_T_PMDLDOCNO     VARCHAR2(20)
28 PMDL_T_PMDLDOCDT     DATE
29 XMDC_T_XMDCUA020     VARCHAR2(10)
```

调研时点表中有 **323 行、21 个不同 `FR_SESSIONID`**，最早 `2026-12-24 11:45:05`、最新 `2026-12-25 16:25:38`；最新会话 18 行。数据是持续累积的，`cl_fr.4gl` 中只有单独的 `cl_fr_trun_reptable()`（TRUNCATE）辅助函数，`cl_fr_view()` 本身没有看到 DELETE/TRUNCATE。生产上应另定保留/清理策略。此处不摘录具体客户单号。

## 3. 全景链路

```text
【开发期 · T100】
azzi901 新增报表元件（xxx_f01）
    │   f → gzde003=X, gzde005=X, gzde006=3
    ▼
gzde_t ──► adzp188 报表元件设计器
              ├─ 规格：dzga / dzgc / dzgi / dzgj / dzgg / dzgh
              │
              ├─【生成报表元件(4gl)】adzp188_comp_gen
              │      └─ sadzp188_tab_gen → erp/cis/dzx/tab/cisr001_f01.tab
              │            └─ r.c3 → compose_path → f01 模板 → .tgl
              │                  .tgl + .tap → .4gl
              │                  （非 GR：不产 rdd；本例跳过 sadzp188_1）
              │
              └─【生成报表样板】gen_4rp
                     └─ sadzp188_gencpt → 临时 .cpt
                           → 复制到 MNTCPT/cis/zh_CN/cisr001_f01.cpt
                             （.cpt 内含 TableData/Query）

【开发期 · FineReport】
FineReport 设计器远程连接 → 改 CPT 版式/样式/公式
azzi360 样板维护 → gzis_t（模板登记、用户/角色、默认、启停、权限）
                 └─ 不改 CPT，也不生成 4GL

【运行期】
报表作业 → cisr001_f01(tm.wc)
   ├─ cisr001_f01_chk_reptable()  校验 DSREPT.CISR001_F01_T 的列
   ├─ cisr001_f01_sel_prep()      拼 SELECT + FROM/JOIN + WHERE；生成 sid/timestamp
   ├─ cisr001_f01_ins_data()      INSERT INTO dsrept.cisr001_f01_t SELECT ...
   └─ cisr001_f01_rep_data() → cl_fr_view()
         ├─ 从 gzis_t 选模板（用户 → 角色 → default/default；多个则弹选择框）
         ├─ cl_fr_chk_set_url() 取验证码/URL；写 gzgh_t 运行中继
         └─ 打开浏览器（后台作业走 HTTP）
FineReport → CPT → 内置数据集按 fr_sessionid + fr_timestamp 读 DSREPT 临时表 → 渲染/导出
```

## 4. 开发期详解

### 4.1 azzi901：`_f01` 如何进入 FR 分支

`azzi901` 根据新程序名末尾：

- 末尾 `x` → `gzde003=X, gzde005=X`，默认 `gzde006=2`（XG）
- 末尾 `g` → `gzde003=G, gzde005=G`，默认 `gzde006=1`（GR）
- 末尾 **`f`** → `gzde003=X, gzde005=X`，默认 **`gzde006=3`**（FR）
- 末尾 `a` → ABI；`k` → XR（本调研不展开）

`f` 分支的赋值在 `azzi901.4gl` 第 8035–8039 行。另有两个环境前提：

1. 注册 FR 报表元件要看系统参数 `A-SYS-0070`，不为 `Y` 会报 `azz-00462`（同一文件第 7815 行附近）。
2. 运行/模板生成侧另有 `A-SYS-0067`（或外网 `A-SYS-0090`）提供 FRIP、`A-SYS-0071 + ZONE` 提供报表文件挂载根 `MNTCPT`；缺值分别会导致 `lib-00398`、`adz-00271`。这些是 `cl_fr_chk_env_exist()` / `sadzp188_gencpt_get_env_global()` 读取的键，本次未读取明文值。

### 4.2 adzp188：设计器保存什么，不保存什么

`adzp188` 是 **Genero BDL 规格维护程序**（不是 FineReport Designer）。它的关键字段/页签对应关系：

- 基础样板设置、资料表、链接、字段、筛选、参数、排版 → `dzg*` 规格表。
- `FR报表` 不是靠界面文字判断，靠 `gzde_t.gzde006=3`。`adzp188` 在载入元件时读 `gzde006=3` 并置 `dzga003=3`，同时把 `lbl_temptype` 换成 FR 报表、`adzp188_fr_hidden(TRUE)`，并限制为明细型。
- “保存底稿”（`draft_save`）只保存设计数据；“生成报表元件(4gl)”（`comp_gen`）才重新产 `.tab`/代码；“生成报表样板”（`gen_4rp`）才重新产模板。

本例在规格页签里只保存了最基本的取数模型：表清单、27 个字段、`tm.wc` 参数；没有保存关联、筛选、排序、自定义字段和版式行。**大量逻辑是在生成后通过加点补进去的**，这正说明不能把 `adzp188` 当作运行时 SQL 的唯一真相来源。

### 4.3 从规格到 4GL

路径和调用关系如下：

1. **`sadzp188_tab_gen`**（`adzp188_comp_gen` 首先调用）  
   读 `dzga/dzgc/dzgi/dzgj/...`，在 `erp/cis/dzx/tab/cisr001_f01.tab` 产出蓝图 XML。  
   样例 `.tab` 的根节点是 `<assembly ... type="f01" ... sdver="1">`，内部只有：
   - `<define arg="tm.wc(STRING|where condition)">`
   - `<selprep>` 下的 `g_select`、`g_from`、`g_where`（其中 `g_where` 的主表标记为 `isaf_t`）  
   它没有 `mainrep/subrep`，因为 FR 是 `f01` 而不是 GR 的 `g01`。
2. **`r.c3` → `compose_path`**：  
   `adzp188_comp_gen` 用 `cl_cmdrun_openpipe` 调 `r.c3`。`r.c3` 脚本只是 `compose_path` 的包装；后者把 `.tab` 蓝图套入 `f01` 模板生成 `.tgl` 程序骨架，再用 `.tap` 中的加点内容填孔，得到 `.4gl`。  
   样例 `.tgl` 第 1–2 行是“未解開 Section，採用最新樣板產出 / 非 freestyle”，第 16 行注释为“報表 f01 樣板自動產生(Version:2)”。
3. **FR 分支跳过的步骤**：  
   - 不调用 GR 的 `sadzp188_1`（查询/抬头明细汇总分支）
   - 不调用 `sadzp188_gen4rp`（那是生成 Genero `.4rp` 的 GR 分支）
   - 不调用 `r.c ... rdd`（GR 才在这里生成 `.rdd`）
4. **文件落点**：

```text
erp/cis/dzx/tab/cisr001_f01.tab   （生成蓝图，不进 .tzc）
erp/cis/dzx/tgl/cisr001_f01.tgl   （程序骨架）
erp/cis/dzx/tap/cisr001_f01.tap   （加点/客制内容）
erp/cis/4gl/cisr001_f01.4gl       （最终可编译 BDL）
```

`.tzc` 只打包后三样 + `ver`。样例的 `.4gl`、`.tgl` 与现场 `erp/cis` 下对应文件 SHA-256 完全相同（`4gl` 12186 字节、`tgl` 11689 字节），`ver=1.0`，所以本文的源码分析就是现场程序行为。

### 4.4 `sadzp188_gencpt`：自动 CPT 和数据集长什么样

`gen_4rp` 动作在 FR 分支会额外调用 `sadzp188_gencpt`。它做四件事：

1. 从 `dzgh_t` 取列（`dzgh007/009/010/005`），按 `dzgh004` 排序；`l_dzgh010` 空时退回 `l_dzgh007`。  
   同时维护列名去重（重复业务说明追加 `_1`/`_2`…），并生成 SELECT 字段列表。
2. 写一份 FineReport XML：
   - 根 `<WorkBook xmlVersion="20170715" releaseVersion="8.0.0">`
   - 一个嵌入表数据集 `<TableData name="cisr001_f01_t" class="com.fr.data.impl.DBTableData">`
   - 参数 `fr_sessionid`、`fr_timestamp`
   - 数据库连接类 `NameDatabaseConnection`，库名取 `FGL_GETENV("ORACLE_SID")`
   - 查询形如：

```sql
SELECT <按 dzgh 生成的列>
  FROM cisr001_f01_t
 WHERE fr_sessionid = '${fr_sessionid}'
   AND TO_CHAR(fr_timestamp,'YYYY-MM-DD HH24:MI:SS') = '${fr_timestamp}'
```

3. 写基础版式：标题 `title1`、Logo、`title2` 及 `pdate/date_fmt/user_name` 公式；只有 `dzgh005=2` 的明细字段才进入单元格 `DSColumn` 和表头。因此 `dzgh_t` 为空时，生成的模板没有明细列，也没有数据格。
4. 复制到挂载目录：

```text
MNTCPT 或 (A-SYS-0071 + ZONE) / DOWNSHIFT(模块) / 语言 / <报表元件>.cpt
```

样例模块 `CIS`、语言 `zh_CN`，FineReport 侧实际 viewlet 路径是 `<ZONE>/cis/zh_CN/cisr001_f01.cpt`（`<ZONE>` 由环境决定），与该规则一致。目标已存在时先把旧文件复制为 `<name>.cpt.bak`，再覆盖；`gencpt` 不会调用 azzi360，也不注册 `gzis_t`。

**关于“数据集合”**：自动生成的是 **CPT 内部的数据集定义**（`TableData`），不是另外落一个独立的 FineReport 服务器数据集。图中 FineReport 左侧看到的 `cisr001_f01_t` 就是这份模板内数据集；截图里可见的字段（`FR_SESSIONID`、`FR_TIMESTAMP`、`ISAFDOCNO`…）与 `DSREPT.CISR001_F01_T` 的前段列逐项对应。  
**边界说明**：本次通过 HTTP 确认了 CPT 存在、可加载、参数为上述两个；但没有取得可用的只读下载路径，因此没有下载实际 CPT 的 XML。不能保证线上 CPT 的查询、布局与 `gencpt` 默认产物逐字相同；参数元数据与图中数据集字段均和生成规则吻合。

### 4.5 FineReport 设计器与 azzi360

`azzi360` 维护 `gzis_t`（及多语言 `gzisl_t`）：

- 写入 `gzis000`（UUID）、`gzis001`（报表元件）、`gzis002`（样板代号）、权限/角色/用户、默认标志、启停、打印签核等。
- “默认样板”处理在 `azzi360.4gl` 第 5700–5726 行：在同元件/同客制/同角色/同用户下，把新的默认设为 Y、其它设为 N。
- 在源码中检索 `azzi360.4gl`：没有 `sadzp188_gencpt`、`.cpt`、文件复制或上传逻辑。因此它不是模板发布工具；它只是让 T100 知道“用哪个模板代号”。

FineReport 设计器连接的根 URL 与远端配置是应用服务层；自动生成器默认用 `<报表元件编号>.cpt` 作为文件名。对样例，`gzis002` 与 `gzis001` 都是 `cisr001_f01`，所以运行时能自然对应到该 CPT。

### 4.6 运行时如何选模板（`cl_fr_view`）

选择顺序（`cl_fr.4gl` 第 280–420、501–589 行）：

1. 若该报表元件存在任一有效的客制模板（`gzis003` 为 `c` 或 `Y`），**只在客制模板中选**；否则只在标准 `s/x` 中选。
2. 依次取：当前用户专属模板 → 当前用户所属角色模板 → `default/default` 模板。`gzis006=Y` 的默认模板排在最前。
3. 多于一个候选时打开 `cl_fr_s01` 选择窗；只有一个时直接使用。
4. 首页/作业入口路径支持 `g_template`、`gzgq_t`（模板代号映射实际 `gzis002`）和 `azzi988` 参数 `g_choose`；用户提供的《多模板控制》资料描述的就是这一层。该部分属于运行入口分流，不改变 CPT 数据集契约。
5. `gzis000` 写入 `gzgh_t.gzgh002`；`gzis012` 影响多页签地址；实际 URL/验证码由 `cl_fr_chk_set_url()` 产生，本次本地镜像中没有该函数实现（只见调用点）。

## 5. `cisr001_f01` 的最终取数逻辑（以加点后的 4GL 为准）

### 5.1 成品 4GL 的 8 个 section

`cisr001_f01` 共 8 个 section、31 个加点：

```text
description → global → main → _chk_reptable → sel_prep
            → ins_data → rep_data → other_function
```

- `global`：引入 `top_global.inc`、`top_report.inc`，定义 `g_sql/g_tmp_table/g_sql_ins` 等。
- `main`：入口 `PUBLIC FUNCTION cisr001_f01(p_arg1)`；`p_arg1` 就是 `tm.wc`。
- `_chk_reptable`：调用 `cl_fr_check_reptable(g_sql)`，列不匹配则 `g_rep_success='N'` 并 `lib-00438`。
- `sel_prep`：生成 `g_fr_sessionid`、`g_fr_timestamp`，拼 SQL 并 `PREPARE`。
- `ins_data`：一次 `INSERT INTO g_rep_db || 'cisr001_f01' || '_t' SELECT ...` 整批写入。
- `rep_data`：`CALL cl_fr_view()` 进入模板选择/浏览器打开。

### 5.2 关键：加点名字与实际覆盖对象并不一致

当前 `.tap` 里真正有内容的 4 个点，及它对成品代码的实际影响：

| `.tap` 里的点名 | 实际写的内容 | 实际效果 |
|---|---|---|
| `sel_prep.g_from` | `LET g_select = "... isag103*isag015 ... xmda033,NULL ..."` | **覆盖 SELECT 字段列表**，不是 FROM |
| `sel_prep.g_where` | 多行 `LET g_from = " FROM isaf_t LEFT JOIN ..."` | **覆盖 FROM/JOIN**，不是 WHERE |
| `sel_prep.g_order` | `LET g_where = " WHERE isafent = ... AND isafsite = ... AND " ,tm.wc` | **覆盖 WHERE**，不是 ORDER BY |
| `sel_prep.sql.after` | `DISPLAY "g_sql: ",g_sql` | 调试输出（生产是否有意保留需确认） |

`sel_prep.g_select` 这个最像“字段列表”的点反而是空的。读代码时应以 **点的实际 CDATA** 和最终 `.4gl` 为准；这组点位名很可能是历史命名沿用，容易误导。

### 5.3 最终 SELECT、JOIN、WHERE

把四个覆盖按顺序合成后，实际 SQL 等价于：

```sql
SELECT '${g_fr_sessionid}', to_timestamp('${g_fr_timestamp}', 'yyyy-mm-dd hh24:mi:ss'),
       isafdocno, isaf002, pmaal_t.pmaal004, isaf008, isacl_t.isacl004,
       isaf058, ooibl_t.ooibl004, ooag_t.ooag011, isaf100, isaf010,
       isaf011, isaf027, isaf029, isaf030, isaf068, isag009, isag005,
       isag004, isag017, isag103 * isag015,
       xmdk_t.xmdkdocno, xmdk_t.xmdkdocdt,
       xmda_t.xmdadocno, xmda_t.xmdadocdt,
       xmda_t.xmda033, NULL, xmdc_t.xmdcua020
  FROM isaf_t
  LEFT JOIN isag_t  ON isagent = isafent AND isagcomp = isafcomp AND isagdocno = isafdocno
  LEFT JOIN ooef_t  ON ooefent = isafent AND ooef001 = isafcomp AND ooefstus = 'Y'
  LEFT JOIN isacl_t ON isaclent = isafent AND isacl001 = ooef019
                    AND isacl002 = isaf008 AND isacl003 = g_dlang
  LEFT JOIN ooibl_t ON ooiblent = isafent AND ooibl001 = '2'
                    AND ooibl002 = isaf058 AND ooibl003 = g_dlang
  LEFT JOIN pmaal_t ON pmaalent = isafent AND pmaal001 = isaf002 AND pmaal002 = g_dlang
  LEFT JOIN xmdk_t  ON xmdkent = isagent AND xmdksite = isafsite AND xmdkdocno = isag002
  LEFT JOIN xmdl_t  ON xmdlent = xmdkent AND xmdlsite = xmdksite AND xmdldocno = xmdkdocno
  LEFT JOIN xmda_t  ON xmdaent = isagent AND xmdasite = isafsite AND xmdadocno = isag019
  LEFT JOIN xmdc_t  ON xmdcent = xmdaent AND xmdcsite = xmdasite
                    AND xmdcdocno = xmdl003 AND xmdcseq = xmdl004
  LEFT JOIN ooag_t  ON ooagent = isafent AND ooag001 = isaf005 AND ooagstus = 'Y'
 WHERE isafent = g_enterprise
   AND isafsite = g_site
   AND tm.wc
   /* 再加 cl_sql_add_filter('isaf_t') 与 cl_sql_add_mask(...) */
```

原 `.4gl` 中还保留了 `cl_sql_add_filter("isaf_t")`、`cl_sql_add_mask(g_sql)`；上例为了可读省略了它们的作用结果。没有显式 `ORDER BY`，排序/分组由 FineReport 模板或后续公式控制。

参与的 10 张规格内表及业务含义（字典）：

| 表 | 含义 | 用法要点 |
|---|---|---|
| `isaf_t` | 销项发票主档 | 主表；发票号、客户、币别、备注等 |
| `isag_t` | 销项发票来源明细档 | 料件、数量、客户品名、原币税前金额、正负值 |
| `isacl_t` | 发票类型维护多语言档 | 按语言取发票类型说明 `isacl004` |
| `ooibl_t` | 收付款条件主档多语言档 | 按 `ooibl001='2'` 取收款条件说明 |
| `pmaal_t` | 交易对象主档多语言档 | 客户简称 |
| `xmdk_t` | 出货/签收/销退单单头档 | 关联来源单号 `isag002` |
| `xmda_t` | 订单单头档 | 客户订单、订单日期、客户订购单号 `xmda033` |
| `pmdl_t` | 采购单头档 | 只在规格/临时表列名中留下，最终 JOIN 未用 |
| `ooag_t` | 员工数据档 | 发票单位的全名 |
| `xmdc_t` | 订单单身明细档 | 订单行；取 `xmdcua020`（生产工艺） |

另外最终 JOIN 还使用了规格表清单里没有的 `ooef_t`（组织/公司别，用于 `ooef019` 与语言）、`xmdl_t`（出货单单身，用于接到订单行）；`dzgi_t` 中保留的 `pmdl_t` 却不再参与 JOIN。这种“规格内表清单 ≠ 实际 JOIN 表集”的漂移，也只有在最终 `.4gl` 中能看到。

### 5.4 最容易踩的列错位：27/28 列名仍叫 `PMDL_*`

`g_sql` 和 `DSREPT.CISR001_F01_T` 的列名是按**原规格的顺序**建立的，INSERT 按 **SELECT 位置**写入，不看表达式别名。最终 SELECT 第 22–29 项为：

```text
isag103*isag015 → 列 22  ISAG103
xmdkdocno       → 列 23  XMDK_T_XMDKDOCNO
xmdkdocdt       → 列 24  XMDK_T_XMDKDOCDT
xmdadocno       → 列 25  XMDA_T_XMDADOCNO
xmdadocdt       → 列 26  XMDA_T_XMDADOCDT
xmda033         → 列 27  PMDL_T_PMDLDOCNO  ← 名字是采购单号，值实际是客户订购单号
NULL            → 列 28  PMDL_T_PMDLDOCDT  ← 名字是采购日期，值恒 NULL
xmdcua020       → 列 29  XMDC_T_XMDCUA020
```

`cl_fr_check_reptable()` 只验证**临时表与 `g_sql` 声明**的列名/顺序/类型，它不会验证 SELECT 表达式的语义和别名。因此这个错位能通过 `lib-00438` 检查，却很容易让后续在 FineReport 里按列名取数的人误读。维护时要么保持位置并显式注释，要么在安全的版本窗口里新增/改名并同步重建临时表和 CPT 数据集。

### 5.5 `fr_sessionid` / `fr_timestamp` 的生成

`cl_fr_get_sid_timestamp()` 返回：

- `l_sessionid = FGL_GETPID()` 拼上 `CURRENT YEAR TO FRACTION(3)` 去掉分隔符后的时间串
- `l_timestamp = cl_get_current()`

`sel_prep` 把这俩变量带进 SELECT 前两列；插入时它们作为每行 `FR_SESSIONID`、`FR_TIMESTAMP` 的值。`cl_fr_view()` 的运行中继同样使用 `g_fr_timestamp`（写入 `gzgh_t.gzgh007`），并把模板和会话信息交给 URL/中继层；FineReport 数据集则按这两个参数读取同一批行。注意 `FR_TIMESTAMP` 是 `TIMESTAMP(0)`，FineReport 查询用 `TO_CHAR(...,'YYYY-MM-DD HH24:MI:SS')` 做字符串比较，精确到秒；模板参数元数据也确认需要这两个字符串参数。

## 6. 一次新 FR 报表的最小落地清单

1. **前置参数**：确认 `A-SYS-0070=Y`、`A-SYS-0067/0090`（FRIP）、`A-SYS-0071+ZONE`（报表挂载）已按环境设置；准备好 FineReport 路径 `<ZONE>/<模块>/<语言>/` 可写。
2. **azzi901**：新增以 `_f01` 结尾的报表元件；确认 `gzde_t` 的 `gzde003=X, gzde005=X, gzde006=3, gzde008=c`。
3. **T100 设计器**：先迁出程序（用户流程资料要求），再到 `adzp188` 选 `FR报表`。
4. **adzp188**：至少准备一个参数（如 `tm.wc`）、字段清单、表清单。`tm.wc` 若为空，生成的 4GL 会置为 `" 1=1"`。
5. **生成 4GL**：点“生成报表元件(4gl)”；用 `tt dev tzc export` 或设计器看 `.tgl/.tap/.4gl`。业务 SQL 变动优先写在 `.tap` 加点，不要直接改 `.4gl`。
6. **CPT**：首次可用“生成报表样板”快速打底；确认 `dzgh_t` 的明细字段已经按 `dzgh005=2` 存在。**一旦开始在 FineReport 中手工设计，就把它视为独立资产：重产前导出备份；如 `dzgh_t` 为空，绝对不要用自动生成覆盖。**
7. **FineReport 设计器**：远程连接 `<FR_ORIGIN>/digiwin/kanban`（`<FR_ORIGIN>` 为已脱敏的服务入口占位符）；打开 `<ZONE>/<模块>/<语言>/<元件>.cpt`（本例 `<ZONE>/cis/zh_CN/cisr001_f01.cpt`，`<ZONE>` 由环境决定）。数据集保留参数 `fr_sessionid`、`fr_timestamp`，SQL 必须从对应临时表按这两个参数过滤；字段名/顺序与临时表契约一致。
8. **azzi360**：登记 `gzis_t`：元件、模板代号、客制/标准、用户/角色、默认、状态。文件本身的文件名需与 `gzis002` 对应；不是把 `.cpt` 上传到数据库。
9. **测试**：执行报表作业或直接调用元件；观察 `DSREPT.CISR001_F01_T` 是否新增会话行；再核对浏览器里的行数与合计。

### 排障索引

| 现象/错误 | 优先查 |
|---|---|
| `azz-00462` 无法注册 FR 元件 | `A-SYS-0070` 是否为 `Y` |
| `lib-00398` / 缺 `FRIP`/`MNTFR` | `A-SYS-0067/0090`、`A-SYS-0071+ZONE` 或对应 FGL 环境变量；`cl_fr_chk_env_exist()` |
| `adz-00271` 生成时无法写 CPT | `MNTCPT` 挂载目录/权限/语言目录是否存在 |
| `lib-00438` 临时表列失败 | 将 `g_sql` 声明与 `DSREPT.<code>_t` 的 `ALL_TAB_COLUMNS` 按 `COLUMN_ID` 比类型/精度/长度/数量 |
| `azz-00451` 找不到模板 | `gzis_t` 是否存在、状态、客制标志、用户/角色/default；`cl_fr_view` 选择的候选集 |
| FineReport `11300004 没有找到模板文件` | viewlet 路径是否带 `<ZONE>/<模块>/<语言>/`；CPT 是否在对应 reportlets 根下 |
| `ERROR:There is no data!` | `gzis011=1` 时当前会话的临时表行数为 0；检查 WHERE/模板过滤/写入是否失败 |
| 改了 adzp188 但报表没变 | 是否保存底稿 vs 生成 4GL；改动是否写在正确的 `.tap` 点；CPT 是否仍绑定旧字段/旧 SQL |

## 7. 未验证 / 后续建议

1. **`cl_fr_chk_set_url()`、`cl_fr_chk_gzgh013()`、`cl_fr_chk_ac()` 的实现不在本地镜像的 `cl_fr.4gl` 中**（后者只有调用）。所以 URL 具体如何带参、验证码如何签名/消费、FineReport 插件如何读取 `gzgh_t`，本文只描述到调用点，没有反编译或抓包定论。
2. **未取得线上 CPT 的原始 XML**。`/v10/templates/all`、`/v10/report/template/paras`、`/view/report` 的只读 API 证据已足以确认路径、可加载性与两个参数；实际查询/公式/绑定列仍应以 FineReport 设计器导出备份为准。建议首次接手时做一次 `cisr001_f01.cpt` 的离线备份和 XML 审阅。
3. 提供的语雀 PPTX/DOCX 附件链接在本次网络环境下返回登录引导 HTML，没有拿到原始 Office 文本；流程标题与截图按提问正文采用，技术结论均另用源码/现场库/服务器 API 复核。
4. **不要在没有备份时验证“生成报表样板”**。若要验证自动生成，请在测试环境、另建元件或先确认 `dzgh_t` 有当前版本的明细行，并与当前 `.cpt` 做 diff。
5. 本次建议的业务/代码清理项：确认是否保留 `DISPLAY "g_sql"`；把 `sel_prep.g_from/g_where/g_order` 的真实作用写进元件注释；为 `DSREPT.CISR001_F01_T` 定保留策略；评估第 27/28 列名错位是否需要在下一个版本修正。

## 8. 证据索引

本地样例包与解出的原文（均与本次读取的 `.tzc` 逐字节一致）：

- `cisr001_f01(c).tzc` — 原始代码包（现场本地路径已脱敏），SHA-256 `52b822c4f85473268205d402f88f89c1ab9587093b68088a988fe2cb2158e5e6`
- [cisr001_f01.4gl](/D:/我的项目/TT/.agents/docs/t100/fr/evidence/cisr001_f01/cisr001_f01.4gl) — 最终代码，SHA-256 `e9b66f16…c594d4`
- [cisr001_f01.tgl](/D:/我的项目/TT/.agents/docs/t100/fr/evidence/cisr001_f01/cisr001_f01.tgl) — 程序骨架，SHA-256 `63230b6e…3912ca4`
- [cisr001_f01.tap](/D:/我的项目/TT/.agents/docs/t100/fr/evidence/cisr001_f01/cisr001_f01.tap) — 加点原文，SHA-256 `de59a635…6ae54df`
- [ver](/D:/我的项目/TT/.agents/docs/t100/fr/evidence/cisr001_f01/ver) — `1.0`

T100 生成链源码（某客户环境只读镜像，以下服务端路径已脱敏）：

- 服务端源码路径（已脱敏）：`erp/adz/4gl/adzp188.4gl` — FR 分支 1488–1516；`gen_4rp` 4035–4133；`adzp188_comp_gen` 8868–8954
- 服务端源码路径（已脱敏）：`erp/adz/4gl/sadzp188_tab.4gl` — 蓝图生成 116–243、286–385；FR 字段别名 1002 附近
- 服务端源码路径（已脱敏）：`erp/adz/4gl/sadzp188_gencpt.4gl` — 入口 127–366；模板变体 380–580；复制挂载 591–632；路径 681–726
- 服务端源码路径（已脱敏）：`erp/azz/4gl/azzi901.4gl` — `f` 分支 8019–8047；A-SYS-0070 门禁 7815 附近
- 服务端源码路径（已脱敏）：`erp/azz/4gl/azzi360.4gl` — 新增 3017–3090 / 4247；默认模板 5700–5726；无 CPT 生成路径
- 服务端源码路径（已脱敏）：`com/lib/4gl/cl_fr.4gl` — `cl_fr_view` 138–1007；行数校验 251–265；模板选择 280–420；中继写入 846–878；`cl_fr_check_reptable` 1584–1678；`cl_fr_get_sid_timestamp` 1730–1759；环境检查 1881–1955
- [codegen/ARCHITECTURE.md](/D:/我的项目/TT/.agents/docs/t100/codegen/ARCHITECTURE.md) — 92–105、122–152、309–346、401–420 行的通用生成模型

现场核验命令（可按需复跑；请先把占位符替换为实际环境值）：

```powershell
tt dev tzc export '<客户工作区>\...\cisr001_f01(c).tzc' -o .tmp\fr-research\cisr001_f01-ws
tt db sql --at '<环境配置>@<ENT>' "select gzde001,gzde003,gzde005,gzde006,gzde008,gzde009 from gzde_t where gzde001='cisr001_f01'"
tt db sql --at '<环境配置>@<ENT>' "select dzga002,dzga003,dzga004,dzga006 from dzga_t where dzga001='cisr001_f01'"
tt db sql --at '<环境配置>@<ENT>' "select dzgc004,dzgc005,dzgc007 from dzgc_t where dzgc001='cisr001_f01' order by dzgc003"
tt db sql --at '<环境配置>@<ENT>' "select gzis000,gzis002,gzis003,gzis004,gzis005,gzis006,gzis011,gzisstus from gzis_t where gzis001='cisr001_f01'"
tt db sql --at '<环境配置>@<ENT>' "select column_id,column_name,data_type,data_length,data_precision,data_scale from all_tab_columns where table_name='CISR001_F01_T' order by column_id"
tt file cat --at '<环境配置>' 'erp/cis/dzx/tab/cisr001_f01.tab'
```

外部参考：

- [FineReport 远程设计](https://help.fanruan.com/finereport/doc-view-1388.html)
- [FineReport Web 页面集成接口（Bearer token）](https://help.fanruan.com/finereport/index.php?doc-view-5082.html)
- 用户提供的语雀资料（流程线索，原始附件链接含用户路径，已脱敏；此处仅保留文件名）：《新增报表流程.pptx》、《可视化报表二次开发.pptx》、《8.帆软报表控制多模版方法.docx》
