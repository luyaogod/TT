# adzp188 FR 规格底表与批量补数调研

> 2026-12-27。对应程序：`erp/adz/4gl/adzp188.4gl`、`sadzp188_tab.4gl`、`sadzp188_gencpt.4gl`、`adzp151.4gl`，以及 `com/lib/4gl/cl_fr.4gl`。
> 只读源码/库/样例，**没有实际执行写库、设计器保存/生成或重跑**。下面的“会”均属于源码逻辑，需要用户以 UI 和实际重产验证。本文用于技能维护；通用操作卡见技能内的自包含参考。

## 1. 作用域与五张表

所有 FR 规格子表的真正作用域是 **元件号 + 版次 + 归属/客制标识 `g_code_ide`**，不是单独的元件号，也不是“客户编号”。现场 FR 主档 81 条（34 条 `c/DCS`、47 条 `s/DIGIWIN`）的 `dzcci/dzgc/dzgd/dzgj` 的 `cust/identity` 都与头部一致。

| 表 | 主键 | 关键列/取值 |
|---|---|---|
| `dzga_t` 主档 | `dzga001,dzga002,dzga006` | `001` 元件；`002` 版次；`003` 报表工具：**FR=3**；`004` 报表类型：**新 FR 档=2 明细**（旧存量有例外，不用于指导）；`005` 客户编号 `g_cust`；`006` 归属 `g_code_ide`；`dzgastus='Y'`；`dzgaownid/owndp,dzgacrtid/crtdp/crtdt,dzgamodid/moddt` 审计；**没有 `dzgamoddp`** |
| `dzgi_t` 资料表 | `dzgi001,dzgi002,dzgi003,dzgi006` | `003` 顺序（从1连续，**1=主表**）；`004` 表编号；`005` `g_cust`；`006` `g_code_ide` |
| `dzgc_t` 字段 | `dzgc001,dzgc002,dzgc003,dzgc009` | `003` 输出顺序；`004` 字段变量/编号；`005` 处理类型；`006` 普通 N/自订 Y；`007` 来源表别名或自订参照表；`008` cust；`009` identity |
| `dzgd_t` 自订定义 | `dzgd001,dzgd002,dzgd003,dzgd008` | `003` 自订字段编号；`004` 型态参照 `表.字段`；`005` 说明；`006` 公式（varchar2 2000）；`007` cust；`008` identity；**没有排序列**，输出位置由 `dzgc003` 决定 |
| `dzgj_t` 参数 | `dzgj001,dzgj002,dzgj003,dzgj008` | `003` 参数顺序；`004` 参数名；`005` 型态：`0`=STRING，否则参照字段；`006` 说明；`007` cust；`008` identity |

`g_cust = FGL_GETENV("CUST")`（`adzp188.4gl:693`）。现场客制行是 DCS、标准行是 DIGIWIN；**不能写死**。`g_code_ide` 由 `cl_adz_get_code_curr_revision(...)` 取得（`adzp188.4gl:1417–1431`，底层 `com/lib/4gl/cl_adz.4gl:131–149,165–188`），**版次也从目标程序当前版取，不要默认 1**。

### 1.1 自订字段的合法性

- UI 的新自订编号要求以 `l_` 开头、长度 ≤30：`adzp188.4gl:2804–2805`；普通字段则存裸字段名、不带表前缀。
- `dzgc005` 枚举：1 Both、2 仅萃取演算、3 仅印出（`adzp188.4gl:11723–11735,7263–7273`）。现场全部 FR 存量只有 1；生成器按 2/3 分开取 SELECT/PRINT 定义（`sadzp188_tab.4gl:652–659,1371–1376`）。**建议 FR 全用 1**，2/3 对 FR 的位置插入未验证。
- `dzgd004` 是“参照表.字段”，不是 SQL 类型名。默认 `type_t.chr30`；可选的 `type_t` 列（实测 `tt dict r.t type_t --full` 共 76 列）：字符 `chr1/2/3/4/5/6/7/8/9/10/12/14/18/20/21/30/37/50/80/100/200/300/500/1000/2000/4000`；日期 `dat`；数值 `num5,num10,num15_3,num20,num20_6,num25_6,num26_10,num10_0,num10_6,num20_10,num22_2,num32_15,num5_0,num5_3,num6_3,num7_3` 等；还有 blob/clob。也可参照真实业务字段。
- `dzgd006` 是**取值公式**。界面默认是文本 **`NULL`**（数据库字符串 `'NULL'`，生成器输出 SQL 空值）；`"0"` 为数值 0，`"''"` 为空串；复杂公式按 adzp188 的 `trim(别名.字段)` 语法转换（`adzp188.4gl:15464–15481`、`sadzp188_tab.4gl:1036–1113`）。**不要写 SQL SELECT/中文说明；若要由 AI 在 `_fNN` 加值点最终取值，先保留 `'NULL'`。** 若该列留 SQL NULL 而非 `'NULL'`，不是界面默认路径，未保证可靠。
- `dzgj_t` 新建默认：`dzgj003=1,dzgj004='tm.wc',dzgj005='0',dzgj006='where condition'`；没有时会尝试自动补：`adzp188.4gl:5082–5086`。生成器把 `0` 写为 `tm.wc(STRING|where condition)` 定义（`adzp188.4gl:1203–1215`）。

### 1.2 后台写头部/子表的边界

正常 UI `draft_save` 新建 `dzga_t` 时设：`dzgastus='Y'`、owner/creator=当前 `g_user`、部门 `g_dept`、创建时间 `cl_get_current()`、`g_cust`、`g_code_ide`；新建不赋 mod 字段，后来更新才设 `modid=当前用户,moddt=当前时间`（`adzp188.4gl:8100–8132`）。**没有源证支持用某人的工号/部门/写死的 DCS 造头**；后台合成不保证与 UI 一致，故稳妥流程是用户在设计器保存出头部，AI 只批量补子表并使用头部的 `dzga005/006`。若全空，应让用户 UI 建好并生成/迁出，不凭脚本假装已经建了程序/版次。

UI 保存不是增量更新子表：它按 `001+002+g_code_ide` 整组 DELETE 后从内存临时表 INSERT `dzgb/dzgc/dzgd/dzgf/dzgj/dzgi`（`adzp188.4gl:8171–8213`）。**绕过 UI 写 DB 后必须关闭重开 adzp188，使画面从 DB 重新载入**；在仍持旧内存的窗口继续保存，会把 SQL 刚插的行覆盖回去。幂等/条件只应作用于当前 code/version/identity；不要清同号其他版次/归属。

## 2. UI 保存、生成链、临时表副作用

### 2.1 动作边界

- **保存底稿**：只保存设计输入（动作 `4148` 设 `g_stus='draft_save'`）。FR 的自动 `gzis_t` 分支包在 `IF g_stus='comp_save'`（`8317`）内，**只点保存底稿不会建登记**。
- **生成报表元件(4gl)**：`4217` 设 `g_stus='comp_save'` 再调 `adzp188_draft_save`；此时若 FR 还没有默认 `gzis_t`，才会在 `8445–8508` 补建 `default/default` 登记（不等于 CPT 已发布）。然后 `adzp188_comp_gen` → `sadzp188_tab_gen` → `r.c3/compose_path` → F01 分支 → 生成 `.tgl/.4gl` 并编译，临时表也在此链路校验/创建。**不会调 `sadzp188_gencpt`，不生成/覆盖 CPT。** 生成调用返回值没有在 `adzp188.4gl` 里严格检查，不能只凭“动作结束”判定编译成功；以实际文件/编译消息为准。
- **生成报表样板**：`gen_4rp` 先 `comp_save` 保存，重建 `dzgh_t`（从内存排版模型 `adzp188_type2_tmp`，空列表则空），再 `adzp188_comp_gen`，再调 `sadzp188_gencpt` 写 CPT 并复制（`adzp188.4gl:4035–4124`）。所以它不是“保存”也不是只多一张 CPT，而是会一起重产 4gl/临时表并重写排版表。

### 2.2 临时表谁维护

- 生成链 `adzp151` 会先在字段前加固定两列：`fr_sessionid` 来自 `gzgh_t.gzgh013`（VARCHAR2 255），`fr_timestamp` 来自 `gzgh_t.gzgh007`（TIMESTAMP(0)）（`adzp151.4gl:1550–1552`）。
- `adzp151_check_reptable` 对 `ALL_TAB_COLUMNS` 查存在/名称/COLUMN_ID/类型/长度/精度/总列数；不一致或不存在→`adzp151_drop_tmptable`（DROP）→`adzp151_create_reptable`（CREATE + GRANT）（`adzp151.4gl:206–215,2225–2339,2359–2452,2473–2513`）。
- **结构变化重产会丢失该临时表历史数据；结构完全相同则复用。** 不要在已有 CPT/在生产使用窗口随意重产；先备份/协调，让模板设计者同步列契约。不要手改临时表。
- 运行入口 `_chk_reptable` 调 `cl_fr_check_reptable(g_sql)` 只做再校验：表缺失/列不符→`g_rep_success='N'`+`lib-00438`，不会替你建表（`com/lib/4gl/cl_fr.4gl:1584–1678`）。
- `ins_data` 是单条 `INSERT INTO <g_tmp_table> <g_sql_ins>`，没有列清单，位置写入；SELECT 0 行时 INSERT 仍成功，不一定触发无数据报错。`g_sql_ins` 已由 `sel_prep.sql.before` 后的 `g_where=..., cl_sql_add_filter`、`g_sql=...`、`cl_sql_add_mask`、`g_sql_ins=g_sql` 决定。实际运行还依赖入口和模板层，详见 `development-workflow.md`。

### 2.3 gencpt 与 `dzgh_t`

`sadzp188_gencpt.4gl:182–236,245–273,380–515,591–632,681–726`：

- 数据集是 `.cpt` 内嵌 `TableData name="<code>_t"`，参数 `fr_sessionid`/`fr_timestamp`；连接是 `NameDatabaseConnection`，库名取 `FGL_GETENV("ORACLE_SID")`；查询：
  `SELECT <按 dzgh 生成的列> FROM <code>_t WHERE fr_sessionid='${fr_sessionid}' AND TO_CHAR(fr_timestamp,'YYYY-MM-DD HH24:MI:SS')='${fr_timestamp}'`。
- **列完全来自 `dzgh_t`**（按 001/002/003/012 键），不来自 `dzgc_t`。字段名优先 `dzgh010`，空则 `dzgh007`；展示别名取来源字段字典说明/自订 `dzgd005`，重复自动 `_1/_2`。仅 `dzgh005='2'` 的单身行画表头/DSColumn 数据格。`dzgh` 为空 → SELECT 列清单为空（`SELECT  FROM ...`）→ 运行数据集 `ORA-00936`。
- 只做保存/生成 4gl 不会给 FR 写 `dzgh`（保存 `dzgh` 在 GR 分支；`adzp188.4gl:8214–8250`）。只有点“生成报表样板”才重建；在 adzp188 没配任何排版时为空。现场 FR 81 条里 57 条有 dzgh，说明“FR 必然为空”不成立，准确表述是“未做排版 / 当前版次无排版才空”。
- gencpt 写 TEMPDIR 后复制到 `<MNTCPT>/<模块小写>/<语言>/<code>.cpt`，缺目录报 `adz-00271`。目标存在时先复制为单层 `.bak` 再覆盖；无合并。**CPT 一旦人工画过就是独立资产，误点不可逆。**

## 3. 批量补规格的建议与 SQL 生成

### 3.1 推荐安全流程

1. 用户用 UI 建好/迁出 `_fNN`，adzp188 查到并保存底稿，得到正确头部（当前版次/`dzga005`/`dzga006`/参数 `tm.wc`）。
2. 只读核对目标 key 的 `dzgi/dzgc/dzgd/dzgj` 现有行；若已有不少规格，默认不覆盖，改走 UI 或备份后受控修改。
3. 生成 **仅补空子表** 的 SQL。最好用脚本：`tt-dev-fr/scripts/adzp188_sql.py` 从 JSON 产出 `INSERT ... SELECT FROM dzga_t`，`dzgi005/dzgi006/dzgc008/dzgc009/dzgd007/dzgd008` 从头部复制，不在脚本写死 `g_cust`、工号、时间、DCS。默认不输出 DELETE；`--replace` 只在明确允许覆盖时输出精确 key 的 DELETE。
4. 用户关闭 adzp188 → 备份 → Oracle 客户端执行 → 核 counts/sequence/自定义配对 → commit → 重开 adzp188 → UI 看得到 → 保存底稿/生成 4gl。
5. 生成后只读核 `ALL_TAB_COLUMNS` 与 `g_sql`。如果结构变化，临时表会被 DROP/CREATE；CPT 数据集/列绑定需同步。

### 3.2 行类型示例（占位）

- 资料表：`dzgi(001,002,003,004,005,006) = (code,ver,seq,table,h.dzga005,h.dzga006)`
- 普通字段：`dzgc(001,002,003,004,005,006,007,008,009) = (code,ver,seq,field,'1','N',source_table,h.dzga005,h.dzga006)`
- 自订定义：`dzgd(001,002,003,004,005,006,007,008) = (code,ver,l_field, 'type_t.chrN' 或 真实表.字段, desc, 'NULL', h.dzga005,h.dzga006)`
- 自订字段：同位置的 dzgc = `(code,ver,seq,l_field,'1','Y',参照表,h.dzga005,h.dzga006)`
- 参数：`dzgj=(code,ver,1,'tm.wc','0','where condition',cust,identity)`（若已存在，不要重复插）

关键校验：`seq` 从 1 连续；每个 `dzgc006='Y'` 有同 key 的 `dzgd`；`fields` 业务顺序 = 临时表第 3 列开始的顺序；`dzgc005` 全 1。脚本还要求 plain 字段 `table` 在 `tables` 中（简单直接表模型）；别名连接、复杂公式等不该硬套，走 UI/人工规格。

## 4. 验收只读 SQL

```sql
select gzde001,gzde002,gzde003,gzde005,gzde006,gzde008,gzdestus
  from gzde_t where gzde001='<code>';
select dzgastus,dzga001,dzga002,dzga003,dzga004,dzga005,dzga006
  from dzga_t where dzga001='<code>' and dzga002=<ver> and dzga006='<flag>';
select dzgi003,dzgi004 from dzgi_t
 where dzgi001='<code>' and dzgi002=<ver> and dzgi006='<flag>' order by dzgi003;
select c.dzgc003,c.dzgc004,c.dzgc005,c.dzgc006,c.dzgc007,
       d.dzgd003,d.dzgd004,d.dzgd005,d.dzgd006,d.dzgd008
  from dzgc_t c left join dzgd_t d
    on d.dzgd001=c.dzgc001 and d.dzgd002=c.dzgc002
   and d.dzgd003=c.dzgc004 and d.dzgd008=c.dzgc009
 where c.dzgc001='<code>' and c.dzgc002=<ver> and c.dzgc009='<flag>'
 order by c.dzgc003;
select dzgj003,dzgj004,dzgj005,dzgj006 from dzgj_t
 where dzgj001='<code>' and dzgj002=<ver> and dzgj008='<flag>' order by dzgj003;
select column_id,column_name,data_type,data_length,data_precision,data_scale,nullable
  from all_tab_columns where owner=upper('<schema>') and table_name=upper('<code>_t')
 order by column_id;
```

## 5. 证据 & 未定项

- 源码行号已随各段标注；字典/现场只读核对（2026-12-27 上午）包括：81 条 FR 主档 `dzga003=3`、状态 Y，`dzga004` 77 条=2，另有 3 条=1、1 条空（存量例外）；`dzgc005` FR 全部=1；`dzgi/dzgc/dzgd/dzgj` 的 `cust` 与头一致；`type_t` 76 列列表由 `tt dict r.t type_t --full` 实查。
- 未执行写库/保存/生成闭环；“会自动建 gzis_t”“会 DROP 重建 temp”来自源码和在场表结构，不是本次写测试结果。
- `dzgc005=2/3` 对 FR 未验证（存量无样例），不推荐。
- `dzgd006` 留 SQL NULL 时存量可被生成成 NULL，但不是界面默认；新数据统一写文本 `'NULL'`。
- `compose_path` 为编译二进制，对 adzp151 的关系由调用链/可执行字符串与 f01/f02 代码互证，未做逐行调试。
- 目录中 `README.md` 的旧结论已按本轮复核补注；若与本文件/后续源码有出入，以环境源码+实读数据为准，并更新文档。
