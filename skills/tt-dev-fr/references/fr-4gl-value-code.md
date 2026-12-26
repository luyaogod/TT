# FR 取值代码手册：在正确的位置写对的 SQL

本文件只讲 FR 报表元件的 **数据准备 4GL**。不涉及 FineReport 版式。

## 1. 生成程序长什么样

一个 `xxx_f01` 的 4GL 正常由这些主函数组成：

```text
xxx_f01(p_arg1)                    # 入口；p_arg1 是报表调用方给的 where 条件
  ├─ xxx_f01_chk_reptable()        # 用 g_sql 检查目标临时表列
  ├─ xxx_f01_sel_prep()            # 生成会话号/时间，拼 SELECT / FROM / WHERE
  ├─ xxx_f01_ins_data()            # 把结果 INSERT 到报表临时表
  └─ xxx_f01_rep_data()            # cl_fr_view()：选模板、写运行中继、打开 FineReport
```

生成的框架提供了若干 `#add-point`。你的取值代码写在可编辑的加值点里，不直接改 `.4gl`。

### 1.1 `_chk_reptable` 的契约

`g_rep_tmpname[1]` 是临时表名（`<报表元件>_t`）。生成的 `g_sql` 是一串逗号分隔的：

```text
<目标列别名>.<来源表>.<来源字段>
```

前两项固定来自 `gzgh_t`：

```text
fr_sessionid.gzgh_t.gzgh013
fr_timestamp.gzgh_t.gzgh007
```

随后才是输出字段。`cl_fr_check_reptable(g_sql)` 按 **列数、顺序、列名、类型/长度/精度** 检查目标临时表；不符合就报 `lib-00438`。

所以：

- **临时表的列顺序就是用户的输出字段顺序 + 前两列会话键。**
- 不要用 `SELECT *`；不要自己加减输出列；只改取数表达式但保持位置与类型。
- 如果需求确实要新增/删除/重排列，请用户回 `adzp188` 改字段规格并重生成 4GL，再回来改代码；不要手改 `g_sql` 声明或直接改 DB 临时表。
- 实际列命名以 `ALL_TAB_COLUMNS` 为准；不要凭字段的中文说明猜列名。

### 1.2 会话键怎么来

模板的默认 `sel_prep` 已经：

```4gl
CALL cl_fr_get_sid_timestamp() RETURNING g_fr_sessionid,g_fr_timestamp
```

然后拼出 SELECT 的前两列。你覆盖 `g_select` 时必须保留它们，且位置仍在最前：

```4gl
LET g_select = " SELECT '",g_fr_sessionid,
               "',to_timestamp('",g_fr_timestamp,
               "','yyyy-mm-dd hh24:mi:ss'),", ...
```

不要用 `SYSDATE`、当前时间、常量或只写一个键代替。两者是 FineReport 找“本次这一批行”的配对钥匙。

## 2. 加值点在哪里、什么时候覆盖有效

### 2.1 先读当前骨架，不背点名称

每个报表元件的模板版次可能略有不同。进入 `tt-dev` 工作区后先读：

```powershell
tt dev tzc points ws --editable
tt dev tzc show ws sel_prep.sql.before
tt dev tzc show ws sel_prep.g_select
tt dev tzc show ws sel_prep.g_from
tt dev search "LET g_select"
```

以生成的 `.tgl` / `tt dev at` 结果为准，确认：

1. 默认的 `LET g_select=...`、`LET g_from=...`、`LET g_where=...` 各在哪；
2. 哪些 `#add-point` 在这些默认语句之前、之后；
3. `cl_sql_add_filter(...)`、`cl_sql_add_mask(g_sql)`、`LET g_sql_ins = g_sql` 与 `PREPARE` 的相对顺序。

### 2.2 在 f01 模板里推荐写在 `sel_prep.sql.before`

在常见的 FR `f01` 模板（如 `報表 f01 樣板自動產生(Version:2)`）中，`sel_prep` 的顺序大致是：

```text
sel_prep.before
sel_prep.g_select          ← 在默认 g_select 之前
默认 LET g_select = ...
sel_prep.g_from            ← 在默认 g_from 之前
默认 LET g_from = ...
sel_prep.g_where           ← 在默认 g_where 之前
默认 LET g_where = ...
sel_prep.g_order
sel_prep.sql.before        ← 默认语句都执行完后，筛选/遮罩/拼 g_sql 之前
LET g_where = g_where ,cl_sql_add_filter("<主表>")
LET g_sql = g_select CLIPPED ," ",g_from CLIPPED ," ",g_where CLIPPED
LET g_sql = cl_sql_add_mask(g_sql)
LET g_sql_ins = g_sql
sel_prep.sql.after
PREPARE ... FROM g_sql
```

**最容易踩的坑**：把 `LET g_select` 放进 `sel_prep.g_select`，默认赋值随后把它盖掉，看起来改了却没效果。旧做法把 `g_select` 写进后一个点（例如 `g_from`）是绕开顺序，但非常容易误导。

**推荐**：把完整的 `g_select`、`g_from`、`g_where` 三个赋值都放进 **`sel_prep.sql.before`**。这样一次覆盖、不会被默认值盖掉，还自动经过：

- `cl_sql_add_filter("<主表>")`：保留 T100 的资料过滤；
- `cl_sql_add_mask(g_sql)`：保留资料遮罩；
- `LET g_sql_ins = g_sql`：保证插入用的是你最终拼好的 SQL。

如果当前模板没有 `sel_prep.sql.before` 或顺序不同，找“所有默认赋值之后、`cl_sql_add_filter` / `cl_sql_add_mask` / `g_sql_ins` 之前”的等效点；必要时读生成器或请用户确认模板版次。不要不看骨架就照抄旧点。

### 2.3 不要轻易动 `sql.after` 和 `g_sql_ins`

`sel_prep.sql.after` 位于 `g_sql_ins = g_sql` 之后、`PREPARE` 之前。若在这里只改 `g_sql`，后面的 `INSERT` 仍使用旧的 `g_sql_ins`，两个 SQL 不一致反而难查。除非你完整理解并同时维护 `g_sql` / `g_sql_ins` / `cl_sql_add_mask`，否则**把全部业务 SQL 放在 `sql.before`，不要用 `sql.after` 打补丁**。

排序尤其不要在 `g_where` 里提前拼 `ORDER BY`：后面还会追加 `cl_sql_add_filter` 的条件。输出顺序优先交给 FineReport 的模板/数据集排序；若必须 SQL 排序，用子查询包一层，或按实际骨架在最终 SQL 生成后处理并验证插入用的 `g_sql_ins`。

## 3. 写 `g_select`：严格按位置，不按名字

### 3.1 先列目标列

生成后先查临时表（schema 以实际为准）：

```sql
SELECT column_id, column_name, data_type, data_length, data_precision, data_scale
  FROM all_tab_columns
 WHERE table_name = UPPER('<code>_t') AND owner = 'DSREPT'
 ORDER BY column_id;
```

把结果抄成表：第 1、2 列是会话键；第 3 列是第 1 个业务字段…… 然后逐项写映射：

| 位置 | 临时表列 | 含义 | 计划 SELECT 表达式 | 类型核对 |
|---:|---|---|---|---|
| 1 | FR_SESSIONID | 本次会话号 | 固定 `g_fr_sessionid` 字面量 | 字符 |
| 2 | FR_TIMESTAMP | 本次时间 | 固定 `to_timestamp(... g_fr_timestamp ...)` | TIMESTAMP(0) |
| 3 | <列名> | <业务名> | `<表>.<字段>` | 核对长度/精度 |
| … | … | … | … | … |

**第 N 个表达式对应第 N 个列，位置不能错。** SQL 里写 `AS` 别名不会改变 INSERT 的列位置，也不能修正错位；不要依赖别名“对名字”。

### 3.2 表达式类型要与目标列一致

- 字符列：直接字段或 `TO_CHAR(...)`，注意长度/截断。
- 数值/金额：`NVL(...)`, `ROUND(...)`, `CASE ... END` 或 `CAST(...)`；核对 `NUMBER(p,s)`，不要用会带多余小数位的表达式。
- 日期：按目标列类型给 `DATE` / `TIMESTAMP`；不要给字符串日期糊弄列检查。
- 数量/金额的正负、退款/折让、税额、汇率要在表达式前核对业务口径；不要为了“先跑通”写 `0` 或 `NULL`。
- 当表达式类型不确定时，先用静态测试 SQL 或 `tt db sql` 对少量样本验证，再写进代码。

### 3.3 关键约束

- 必须有 `SELECT`，表达式数量 = 临时表总列数。
- 不写分号 `;`。
- 不使用 `SELECT *`。
- 不重复写 `FR_SESSIONID`/`FR_TIMESTAMP`（它们只在最前面的两列）。
- `g_select` 是多段 BDL 字符串拼接出来的；保留正确引号与逗号，避免少一个逗号/多一个逗号。

## 4. 写 `g_from` 和 `g_where`

### 4.1 关联

- 使用显式 `LEFT JOIN ... ON ...` 或 `INNER JOIN`，不要用几十张表的逗号连接。
- 对多语言说明表：关联键要带语言值，T100 报表显示语言常见变量是 **`g_dlang`**（不要写死语言）。
- 对单据/明细表：确认一对多、多对多关系；如果某个 JOIN 会把一行放大成多行，先跟用户确认粒度，再决定 `DISTINCT`、聚合或去掉不合适的表。
- 别名要与 SELECT/WHERE 中的字段一致；不要和保留字冲突。
- 主表最好不要随意改别名（生成器的 `cl_sql_add_filter("<主表>")` 可能按基础表名来识别）；不要把 `varchar` 与数字比较导致隐式转换。

### 4.2 条件

- `g_where` 要以 `" WHERE "` 开头（占位空串），因为生成器会把它直接接在 g_from 后面。
- 保留调用方传进来的 `tm.wc`：这是原报表条件/打印条件构成的条件，丢掉它会改变用户看到的范围。建议加括号：`" AND (",tm.wc,") "`。
- 企业/据点是否过滤、如何过滤，按表结构和业务口径决定；只能从 `tt dict` 确认真实字段后再写，不要机械硬编码。
- 语言字段、状态字段（有效/作废）、日期区间、单据别等要写清楚；不要复制无关过滤。
- 不要用 `ORDER BY` 当 `g_where` 的结尾（生成器后面还会追加过滤条件）。
- **保持生成器的 `cl_sql_add_filter("<主表>")` 和 `cl_sql_add_mask(g_sql)` 生效**。如果你完全重写了 SQL，仍要让它们作用在最终 g_sql 上；不要自建“看起来等价”的过滤/遮罩来绕开它们。具体入参要用生成器原本的 `<主表>` 或先确认等效性。
- 不要把用户输入/外部字符串未经处理直接拼进 SQL；条件值按 T100 既有参数和过滤机制处理。

## 5. 一个可照着拼的写法（示意，表/字段不是真实业务）

下面的表名和字段是占位示例，只为说明 BDL 字符串拼接和位置关系，不能直接复制到真实报表里编译：

```4gl
# point: sel_prep.sql.before
# 说明：覆盖默认 g_select/g_from/g_where；本段执行后生成器仍会追加过滤/遮罩并组装 g_sql。
LET g_select = " SELECT '",g_fr_sessionid,
               "',to_timestamp('",g_fr_timestamp,
               "','yyyy-mm-dd hh24:mi:ss'),",
               " h.docno, h.docdt, c.cust_name, NVL(d.amount,0), d.qty "
LET g_from   = " FROM demo_h h ",
               " LEFT JOIN demo_c c ON c.ent = h.ent AND c.cust = h.cust",
               " AND c.lang = '",g_dlang,"' ",
               " LEFT JOIN demo_d d ON d.ent = h.ent AND d.docno = h.docno "
LET g_where  = " WHERE h.ent = ",g_enterprise,
               " AND h.site = '",g_site,"'",
               " AND (",tm.wc,") "
```

对应要求：

- 第 1、2 列仍然要由 `g_fr_sessionid`、`g_fr_timestamp` 动态生成；
- 至少有 `docno`、`docdt`、`cust_name`、`amount`、`qty` 这几列，顺序/类型要与 `ALL_TAB_COLUMNS` 逐一相符；
- `g_from` 带 `" FROM "`，`g_where` 带 `" WHERE "`；不要在此再拼最终 `g_sql` 或重复 `cl_sql_add_mask`；
- 生成器的 `cl_sql_add_filter` 和 `cl_sql_add_mask` 会在该点后执行，保留它们。

如果你的 SQL 更复杂（多段 `UNION ALL`、子查询、聚合、窗口函数），先在 `tt db sql` 用静态条件验证结果和行的粒度，再按同样的位置规则放进加值点。不要为了省事在 `ins_data` 或 `rep_data` 里加循环逐行构造。

### 5.1 多步逻辑 / 特殊计算

- 能用一条 SELECT（含 CTE/子查询/聚合/UNION ALL）表达就尽量一条，最容易保证列位置和原子性。
- 必须额外建暂存或多次 INSERT 时，先与用户确认；在 `ins_data.before` 等点里自己检查 `SQLCA.sqlcode`，失败时设置 `g_rep_success='N'` 并返回；不要改变 `cl_fr_view` 的固定入口。
- 新增用户可见的报错/提示需要消息码时，先走 `tt-dev-flow` 和用户配置，不要自己编消息码。

## 6. 用 tt-dev 写回，不要手改包

### 6.1 开工三样与工作区

先加载/遵循 `tt-dev`：

- 修改标记 `<单号>#<项次>`（由用户给，不能编造；用户拒绝时才按 tt-dev 使用 UUID）；
- 工号（用户给；拒绝时按 tt-dev 约定）；
- 环境（用户明确给；禁止自己挑生产环境）。

常用流程：

```powershell
tt dev open <code> --at <环境>@<企业>
cd <code>-<task>
tt dev brief
tt dev status
```

如果程序还没上传/环境里拿不到，先让用户完成 adzp188 生成、设计器迁出或把 `.tzc` 交给 AI；包入口用 `tt dev tzc export <file.tzc> -o <workspace>`，不要手工解包/改 zip。

### 6.2 编辑点

把准备写入的代码先落在工作区 `notes/`（纯文本，勿放真实环境信息），再用：

```powershell
tt dev tzc points ws --editable
tt dev tzc show ws sel_prep.sql.before
tt dev tzc set ws sel_prep.sql.before --file notes/fr-sql.before.txt --dry-run
tt dev tzc set ws sel_prep.sql.before --file notes/fr-sql.before.txt
```

`set` 是整段替换区域正文；写之前确认该点允许编辑（不得随意 unlock section）。超长文本优先用 `patch`，别强行 `set`。写 memo/说明时用客制的 memo 点，遵守 tt-dev 的围栏规则。

### 6.3 验证与交付

```powershell
tt dev status
tt dev verify
tt dev apply
tt dev update --check
tt dev deliver
```

- `verify` 过只说明围栏/管线通过，**不等于 SQL 在数据库跑通**。
- `apply` 之后、交付前，检查 `tt dev update --check` 的输出；不要只交工作区文件。
- 交付后让用户用设计器 F6/F7 上传/编译并实际试跑。若你没实际运行/编译，交付说明要写“待用户 F6/F7 验证”，不要谎称已验证。

## 7. 数据验收

1. 让用户用一个能出数的业务条件跑报表。
2. 查目标临时表：`FR_TIMESTAMP` 最新附近是否有新会话、行数是否与报表预期相符（只查聚合/会话键，不在交接里抄真实客户数据）。
3. 再跑一个无数据/过滤掉全部的条件：确认不是旧会话的数据，且页面行为符合预期。
4. 核对：字段值、空值、金额/数量精度与符号、日期边界、语言、`tm.wc` 传入的条件、是否有重复行。
5. 连续跑两次（或换条件），确认 FineReport 的数据集两个参数都绑定，旧行不会混入。
6. 如果字段变化：再查 `ALL_TAB_COLUMNS` 和 FineReport 数据集列（列名/顺序/类型）；通知模板设计者同步。

## 8. 取数代码常见错误对照

| 现象 | 原因 | 处理 |
|---|---|---|
| 改了代码但结果没变 | 写到默认赋值之前（如 `sel_prep.g_select`）；没有 apply/deliver；用户未 F6/F7；或模板用旧数据集 | 读骨架确认点时机；重新 verify/apply/deliver；请用户上传编译；核对 FineReport 数据源 |
| `lib-00438` 临时表列失败 | adzp188 改了字段但临时表未重建，或代码列数/顺序不对 | 让用户回 adzp188 重生成 4GL；重查 `ALL_TAB_COLUMNS` 与 `g_sql`；不要手工改结构糊过 |
| 少一列/多一列/插入失败 | `g_select` 漏了前两列会话键，或漏/多了业务表达式 | 按目标列 1..N 逐个对照，确认前两列仍在最前 |
| SQL 报错语法/找不到列 | 表别名写错、字段名是猜的、T100 Oracle schema 不一致、用了 `ORDER BY` 被过滤条件接在后面 | 用 `tt dict r.t` 核实字段；先在只读 `tt db sql` 缩短/分段验证；把排序交给 FineReport 或最终 SQL 后处理 |
| `ORA-00904` / 字段不存在 | 业务表字段名写错、用了非当前语言表的列、表别名/大小写不匹配 | 确认实际表/字段/别名/语言；不要改字典表来将就 |
| 金额/数量不正确 | 关联放大/重复、符号/含税不含税、除法精度、空值运算 | 明确粒度、测试重复行、显式 `CASE`/`NVL`/`ROUND`；以业务口径为准 |
| 行数变多 | 一对多 JOIN 放大 | 确认粒度；聚合/去重/改 JOIN 条件；不要用 `DISTINCT` 掩盖口径问题 |
| 筛选无效 | 没保留 `tm.wc`、括号优先级、日期/状态没加、过滤被覆盖 | 检查 g_where 与生成器追加条件；用测试 SQL/样本数据比对 |
| 数据越权/不该看的看到或看不到 | 绕过了 `cl_sql_add_filter`/`cl_sql_add_mask` 或过滤字段不对 | 恢复生成器的过滤和遮罩，再确认业务口径；禁止绕过安全上下文 |
| 报表有数据但 FineReport 不显示 | 数据集参数没绑定或绑定错；模板文件路径不对 | 查 `fr_sessionid`/`fr_timestamp` 两参数与 `<ZONE>/<module>/<lang>/<code>.cpt`；不是 T100 取数失败 |
| 使用旧数据 | 数据集只用了一个键，或用常量测试条件 | 两个参数都必须绑定；只清旧行不解决参数错 |

## 9. 代码验收最低清单

- [ ] 入口 `xxx_f01(p_arg1)`、`g_rep_success`、固定两列与 `cl_fr_view()` 保留；
- [ ] `g_select` 表达式数量 = 临时表列数，顺序/类型匹配；前两列由会话键生成；
- [ ] `g_from` 的 JOIN 有明确条件，没有笛卡尔积；主表/别名与 `cl_sql_add_filter` 入参一致；
- [ ] `g_where` 包含 `WHERE` 与保留的 `tm.wc`，企业/据点/语言/状态条件符合口径；
- [ ] `cl_sql_add_filter`、`cl_sql_add_mask`、`g_sql_ins = g_sql` 仍在生效；
- [ ] 没有未授权的调试输出/硬编码真实环境信息；
- [ ] `tt dev verify`、`apply`、`deliver` 完成，用户已实际 F6/F7 和试跑（或清楚标注待验证）；
- [ ] FineReport 模板设计者拿到最新列契约（字段增删后已同步）。
