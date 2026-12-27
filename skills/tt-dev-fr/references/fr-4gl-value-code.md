# FR 取数 4GL 开发手册

本文只讲 **`_fNN` FR 报表元件的数据准备程序**（含最终 SELECT/JOIN/WHERE），不涉及 FineReport 版式。用 `tt-dev` 工作区改代码，不直接动 `.4gl/.tap/.tzc`。

## 1. 生成程序和两条契约

常见 f01 程序的骨架：

```text
<element>_f01(p_arg1)
  ├─ <element>_f01_chk_reptable()  检查临时表的列名/顺序/类型是否等于 g_sql 声明
  ├─ <element>_f01_sel_prep()      生成会话键；拼 g_select/g_from/g_where；加过滤/遮罩；PREPARE
  ├─ <element>_f01_ins_data()      INSERT INTO <g_rep_db><element>_f01_t SELECT ...
  └─ <element>_f01_rep_data()      调 cl_fr_view()：按 azzi360 登记选模板、打开 FineReport
```

- `p_arg1` 是入口传进来的 where 条件串，赋给 `tm.wc`；为空时生成器给 `" 1=1"`。不要丢掉它。
- 临时表名 = 报表 schema + 元件号 + `_t`；`g_rep_db` 为空时 `DSREPT` 是常见默认值，但以生成结果为准。
- **固定前两列**：`FR_SESSIONID VARCHAR2(255)`、`FR_TIMESTAMP TIMESTAMP(0)`。由 `cl_fr_get_sid_timestamp()` 产生本次的 `g_fr_sessionid`/`g_fr_timestamp`，再由默认 `g_select` 写入。不要改用 `SYSDATE`、常量或只写一个。
- `_chk_reptable` 的 `g_sql` 是“临时列名.来源表.来源字段”的声明串，不是最终 SELECT；`cl_fr_check_reptable(g_sql)` 会把声明和 `ALL_TAB_COLUMNS` 按 `COLUMN_ID` 比对。它**只校验，不建表/改表**；不一致会 `lib-00438` 并停止。它不会验证 SELECT 表达式语义，所以位置对但取错列也可能通过检查，必须自己对业务值。
- `ins_data` 最终执行 `INSERT INTO <临时表> <g_sql_ins>`；**没有列清单，完全按 SELECT 位置写入**。别靠 `AS` 别名修正位置。

## 2. 找到正确的加值点：读当前骨架，不背点名

FR f01 常见模板（Version:2）的 `sel_prep` 顺序如下，**每次仍以当前 `.tgl`/合成后的 `.4gl` 为准**：

```text
sel_prep.before                     ← 此时 g_fr_sessionid/g_fr_timestamp 还未赋值
sel_prep.g_select                   ← 点在默认赋值之前
CALL cl_fr_get_sid_timestamp()
默认 LET g_select = 会话键 + 默认字段
sel_prep.g_from                     ← 在默认 FROM 之前
默认 LET g_from = 资料表清单…
sel_prep.g_where                    ← 在默认 WHERE 之前
默认 LET g_where = " WHERE ",tm.wc
sel_prep.g_order
sel_prep.sql.before                 ← 默认 g_select/g_from/g_where 都已赋值，尚未加过滤/遮罩/复制
LET g_where = g_where, cl_sql_add_filter("<主表>")
LET g_sql = g_select || " " || g_from || " " || g_where
LET g_sql = cl_sql_add_mask(g_sql)
LET g_sql_ins = g_sql
sel_prep.sql.after
PREPARE … FROM g_sql
```

**推荐把三段覆盖全放进 `sel_prep.sql.before`**。在这个点：

- `g_fr_sessionid`/`g_fr_timestamp` 已有值，可以写前两列；
- 默认的本位赋值都执行过了，不会再盖掉你的；
- 生成器的 `cl_sql_add_filter`、`cl_sql_add_mask`、`g_sql_ins = g_sql` 仍会接着执行，最终 INSERT 用的就是你拼好的 SQL。

不要写在 `sel_prep.g_select`（随后默认值覆盖），也不要为了抢顺序把 SELECT 写到 `g_from` 点这种“借用下一点”的做法。不要只在 `sql.after` 改 `g_sql`：那只影响 PREPARE，不影响已复制的 `g_sql_ins`，插入会用另一条 SQL；也不要自己重写 `g_sql_ins` 绕过遮罩。

进入工作区先看实际点：

```powershell
tt dev brief
tt dev tzc points <ws> --editable
tt dev tzc show <ws> sel_prep.sql.before
tt dev find <ws> --intent …          # 按工作区索引/大纲找默认 g_select 等
```

如果当前程序没有 `sel_prep.sql.before` 或顺序不同，找“默认的三段赋值之后、`cl_sql_add_filter`/`cl_sql_add_mask`/`g_sql_ins` 之前”的等效可编辑点。不要解锁框架区段或改框架生成文件。

## 3. `g_select`：按位置，不按名字

打开工作区后先看实际临时表列和生成的 `g_sql`，把目标逐列列表抄下来：

| 位置 | 临时表列 | 含义 | SELECT 表达式 | 核对 |
|---:|---|---|---|---|
| 1 | `FR_SESSIONID` | 本次会话号 | 字面量 `g_fr_sessionid` | 字符串 |
| 2 | `FR_TIMESTAMP` | 本次时间 | `to_timestamp('<g_fr_timestamp>','yyyy-mm-dd hh24:mi:ss')` | TIMESTAMP(0) |
| 3 | `<列1>` | 业务字段 1 | `<表.字段>` / 计算表达式 | 与列类型/长度一致 |
| … | … | … | … | … |
| N | `<列N>` | 业务字段 N | … | 与列类型/长度一致 |

- 表达式总数 = 临时表总列数，以当前 `ALL_TAB_COLUMNS` 的 `COLUMN_ID` 为准；字段重排/增删后重新对照。
- 字符列需考虑长度；数值/金额用 `NVL`、`ROUND`、`CASE`、`CAST` 等得到正确类型和精度；日期要得到 `DATE/TIMESTAMP`，不要拿字符串凑。表达式实际类型与目标列不一致会由 `_chk_reptable` 或 INSERT 暴露。
- 不写分号、不用 `SELECT *`；前两列只在最前面一次。
- SQL 别名在这里没有“对齐列名”的作用；值是否属于第 N 列，取决于 SELECT 第 N 个位置。

最小 BDL 形状（表、字段、表达式全部是占位示意）：

```bdl
# point: sel_prep.sql.before
LET g_select = " SELECT '",g_fr_sessionid,
               "',to_timestamp('",g_fr_timestamp,
               "','yyyy-mm-dd hh24:mi:ss'),",
               " <列3表达式>, <列4表达式>, ..., <列N表达式>"

LET g_from   = " FROM <主表> h",
               " LEFT JOIN <辅助表> a ON a.<企业别列> = h.<企业别列>",
               "   AND a.<键列> = h.<外键列> AND a.<语系列> = '",g_dlang,"'"

LET g_where  = " WHERE h.<企业别列> = '",g_enterprise CLIPPED,"'",
               " AND h.<据点列> = '",g_site CLIPPED,"'",
               " AND (",tm.wc CLIPPED,") ",
               " AND <其他条件>"
```

> 这里的企业/据点/语言列的**真实列名与类型必须查字典**；上面只是演示 BDL 字符串拼接。不要把 `g_enterprise` 当字符给数值列，或反过来。若不需某条件就不要机械抄。

## 4. `g_from` / `g_where`：业务口径写准确

- 显式 `LEFT JOIN` / `INNER JOIN` 搭配 `ON`；清楚主表（通常保持生成器用的主表原名，因为默认 `cl_sql_add_filter("<主表>")` 按它）与每个一对多表的基数。
- 多语言说明表连接必须带语言键（T100 报表常见 `g_dlang`）；不要写死中文/英文。SCC/ACC 翻译按实际分类码/语言字段查，不凭数字猜。
- 说明、姓名等要 **LEFT JOIN**，不能因为查不到说明就把主业务单丢掉。
- 单头粒度报表里不要直接 JOIN 一对多明细后 `DISTINCT` 了事：先按“单头键+去重”聚合/子查询，再回主表。例如一单多个原因：内层 `SELECT DISTINCT` 原因，再按单头 `LISTAGG(...) WITHIN GROUP(ORDER BY …)`，最后 LEFT JOIN；分号分隔、排序、截断长度按蓝图。
- `g_where` 以 `" WHERE "` 开始、保留 `tm.wc` 并加括号：`AND (",tm.wc,")`；不要在此写 `ORDER BY`，因为后面还追加过滤条件。排序交给 FineReport 或最终 SQL 包一层后再排。
- 过滤企业/据点：确认字段属于主表；`g_enterprise`/`g_site` 等上下文来自 T100。不能为了跑通而删掉过滤/遮罩；如果完整重写后默认 `cl_sql_add_filter("<主表>")` 的入参失效，修正主表别名策略，不要直接删掉该调用。
- 不做字符串拼 SQL 接收用户输入，不把工号、客户名等真实敏感信息写入注释/交付说明。

## 5. 数据验收（写完代码但还没算完）

编译上传前先用**只读 SQL 原型**验证粒度/口径；上线后让用户实际跑。至少：

1. 有数据的条件、无数据或不同过滤条件的各一组；查临时表最新会话的 `FR_SESSIONID`、`FR_TIMESTAMP`、行数。
2. 与业务主表同条件行数对照，确认没有因 lookup / 一对多 JOIN 翻行；抽查姓名、说明、金额/数量精度、空值、日期边界、语言。
3. 连续运行两次/换条件，确认 FineReport 只读对应本次两个键，旧会话不混入。
4. 用户 F6/F7 上传编译后再实测。没有编译/运行证据就写“待验证”，不要拿 `verify` 冒充 SQL 跑通。
5. 表结构改了：重新对照 `g_sql`、`ALL_TAB_COLUMNS`、CPT 数据集字段；提醒模板设计者重绑。

## 6. 用 `tt-dev` 写回，不手改包

开工前先按 `tt-dev` 取得三样：修改标记、工号、环境；缺一不动 T100 代码。常用：

```powershell
tt dev open <element> --at <环境>@<企业>
cd <工作区>
tt dev brief
tt dev status
tt dev tzc points <ws> --editable
tt dev tzc show <ws> sel_prep.sql.before
tt dev tzc set <ws> sel_prep.sql.before --file notes/fr-sql.before.txt --dry-run
tt dev tzc set <ws> sel_prep.sql.before --file notes/fr-sql.before.txt
tt dev verify
tt dev apply
tt dev update --check
tt dev deliver
```

- 工作区/包可能由用户先迁出/上传；环境里没有时用 `tt dev open` 拉取，或让用户交 `.tzc` 后 `tt dev tzc export <包> -o <目录>`。不要手工解 zip。
- `set` 是整段替换，写之前处理围栏和现有内容；超长用 `patch`。别直接改 `.tap/.4gl/.tgl` 或用 cmd 写原包。
- `verify/apply` 只证明包围栏/管线通过，不证明数据库 SQL 或编译成功。交付说明写明改了点名、列映射、未验证项；用户上传编译后由 Agent 继续验收。
- 若只需读/取数验证，不因“看一下”去 `apply` 或写库。

## 7. 常见问题

| 现象 | 优先查 / 处理 |
|---|---|
| 改了点没效果 | 是不是写在默认赋值之前；是否 `verify/apply/deliver` 且用户 F6/F7；重新看当前骨架/包内 CDATA |
| `lib-00438` | `g_sql` 的临时表声明与实际 `ALL_TAB_COLUMNS` 逐列不符；回 adzp188 修规格并重产，不手工改表 |
| 少列/多列/插入失败 | 漏了前两列会话键、业务表达式多了/少了、末尾多余逗号；按位置全量对照 |
| SQL 报标识符/列不存在 | 字典/来源别名写错；先只读跑原型验证；区分 T100 源码表与 SQL Oracle schema |
| 行数翻倍/金额翻倍 | 一对多 JOIN 放大；聚合/去重/核对粒度；不要用 `DISTINCT` 掩盖 |
| 金额/数量小数或符号不对 | 源字段类型、含税/未税、正负、`ROUND`/`CAST`；以业务口径为准 |
| 上下文过滤或遮罩失效 | 是否绕过了 `cl_sql_add_filter`/`cl_sql_add_mask`；主表别名是否仍匹配；恢复生成逻辑 |
| 用户预览无数据但 T100 没报错 | 查最新会话是否 0 行、WHERE/`tm.wc`、插入是否成功；细查数据集两个参数是否正确。不要只看 `gzis011` 就下结论（常规 f01 路径和独立模板运行路径不同） |
| 数据集 `ORA-00936: 缺少表达式` | 很可能是自动 CPT 的 SELECT 列清单为空（`dzgh_t` 空）；给模板显式列数据集，不要重产覆盖已画模板 |
| 旧数据串进报表 | 数据集只用了一个键、用了 `1=1`、清旧行替代参数绑定；必须两个参数都绑定到本次值 |
| 改完 adzp188 后旧列还在 | 用户没 F6/F7、CPT 数据字段未重取、临时表被重建后数据旧；分别检查 |

**交付前最低清单**：`g_select` 表达式数=列数且顺序/类型逐位匹配；首两列动态会话键保留；JOIN 有明确关联；`tm.wc` 与上下文过滤还在；遮罩调用未被绕开；`verify/apply/deliver` 完成并记录；用户上传编译及实际试跑已有/明确列待验证；给模板设计者的列契约与临时表一致。
