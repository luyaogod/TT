# FineReport 数据集、azzi360 与数据交接

这个阶段只解决“数据怎么接、模板怎么被运行找到”。FineReport 的版式、合并、列宽、字体、公式、图形、合计布局由模板设计者负责；Agent 不直接画或修改 `.cpt`。

## 1. 数据交接卡（给模板设计者）

先确认临时表已由 T100 生成，列信息用 `ALL_TAB_COLUMNS` 实查。把下面卡片一次性给用户：

```markdown
## FR 数据交接卡 — <报表名>

- 报表元件：<element>（_fNN 取数程序）
- 临时表：<报表 schema>.<element>_t（每次运行追加一批行；FineReport 只读）
- 固定参数：
  | 参数 | 类型 | 含义 |
  |---|---|---|
  | fr_sessionid | String | 本次运行的会话号，来自 T100 的 FR_SESSIONID |
  | fr_timestamp | String | 本次运行时间，格式 YYYY-MM-DD HH24:MI:SS |
- 数据集 SQL（显式列；原名版）：
  SELECT <COL_1>,
         <COL_2>
         -- ...依次列完所需业务列...
    FROM <报表schema>.<element>_t
   WHERE fr_sessionid = '${fr_sessionid}'
     AND TO_CHAR(fr_timestamp,'YYYY-MM-DD HH24:MI:SS') = '${fr_timestamp}'

- 列清单（按实际 COLUMN_ID；列名/类型从临时表抄，不要凭中文猜）：
  | 顺序 | 临时表列名 | 建议显示名 | 类型 | 口径/备注 |
  |---:|---|---|---|---|
  | 1 | FR_SESSIONID | —（内部键，不展示） | VARCHAR2(255) | 会话过滤 |
  | 2 | FR_TIMESTAMP | —（内部键，不展示） | TIMESTAMP(0) | 会话过滤 |
  | 3 | <COL_1> | 显示名 | <类型> | <来源/说明> |
  ...

- 注意：
  - 两个参数都要绑定；不要只用一个或用常量。
  - 业务列若增删/改序/改类型，先改 T100 adzp188 规格并重生成，再同步数据集和模板绑定。
  - 技术列只用于 WHERE；无需放在 SELECT 结果字段树里。
  - 实际 FineReport 连接名、服务地址、账号由设计者在其连接管理中选，不写进交接卡。
```

**总是用显式列清单。** 字段树和列名以 FineReport 当前连接返回为准；临时表列名默认大写。`SELECT *` 只可临时手工诊断，不写进正式模板——它会把技术列也带进字段树，以后加列还会悄悄改变字段集。

## 2. 数据集 SQL

### 2.1 稳妥的“原名版”

```sql
SELECT <COL_1>,
       <COL_2>,
       <COL_3>
  FROM <报表schema>.<element>_t
 WHERE fr_sessionid = '${fr_sessionid}'
   AND TO_CHAR(fr_timestamp,'YYYY-MM-DD HH24:MI:SS') = '${fr_timestamp}'
```

- **`fr_sessionid`**：临时表 `VARCHAR2(255)`，参数为字符串。
- **`fr_timestamp`**：临时表 `TIMESTAMP(0)`，T100 参数的字符串格式是 `YYYY-MM-DD HH24:MI:SS`。所以用 `TO_CHAR(fr_timestamp,'YYYY-MM-DD HH24:MI:SS')` 转列再字符串比较，避免依赖数据库 NLS 的隐式时间转换。不要只比日期、不要换成别的格式。
- 数据集末尾一般**不加分号**，具体按 FineReport 版本的设计器习惯；参数占位写成 `'${fr_sessionid}'`、`'${fr_timestamp}'`，不是 T100 的 4GL 变量。
- 业务列和顺序按临时表实际 `COLUMN_ID` 抄；不必把 `FR_SESSIONID`、`FR_TIMESTAMP` 放进 SELECT。它们在 WHERE 中仍然必须使用。若为排错临时选入，模板里要隐藏，且不要把它当成业务字段。

### 2.2 可选：中文别名版

Oracle 中要使用**双引号**（中文不能裸作别名）。只给业务列加别名，两个过滤键不改：

```sql
SELECT <COL_1> AS "显示名1",
       <COL_2> AS "显示名2",
       <COL_3> AS "显示名3"
  FROM <报表schema>.<element>_t
 WHERE fr_sessionid = '${fr_sessionid}'
   AND TO_CHAR(fr_timestamp,'YYYY-MM-DD HH24:MI:SS') = '${fr_timestamp}'
```

- SQL 别名只影响数据集返回的字段名（FineReport 左侧字段树），**不改临时表列名、不改 adzp188 字段**。随后模板的单元格/公式必须按中文别名重新拖字段或改绑定；按旧列名绑定的内容不会自动跟随。
- 别名在同一 SELECT 中必须唯一；避免夹入双引号、超长或空格/特殊字符。老版本 Oracle 的标识符上限可能按字节计（中文占多字节），名字尽量短；当前库为 AL32UTF8，实测 `AS "中文名"` 可返回中文列名。FineReport 对中文别名的兼容性以该版本为准；出现取数/绑定异常就**粘回原名版**。
- 已有模板已经正常绑定时，别为了好看突然改别名；改一次要逐格重绑，风险不在 T100 取数端。
- 正式数据集里不要把中文别名和旧列名混着引用。

## 3. 自动 CPT：它能帮你什么、什么时候不能用

adzp188 的“生成报表样板”在 FR 分支会调用 `sadzp188_gencpt`，生成一个带数据集的 `.cpt` 并复制到报表目录。它的**列和表头只来自 `dzgh_t` 排版明细**：

- `dzgh` 会生成内嵌 `TableData`（名字通常是 `<element>_t`），带两个参数 `fr_sessionid`/`fr_timestamp`；连接是名字数据库连接（常用 `ORACLE_SID`），SQL 形式：

  ```sql
  SELECT <按 dzgh 生成的列>
    FROM <element>_t
   WHERE fr_sessionid = '${fr_sessionid}'
     AND TO_CHAR(fr_timestamp,'YYYY-MM-DD HH24:MI:SS') = '${fr_timestamp}'
  ```

- 只有 `dzgh005='2'`（单身字段）的行才成为表头/数据格。**如果当前 FR 规格没有在 adzp188 配排版，`dzgh_t` 为空**，生成的 Query 就可能是 `SELECT  FROM <表> WHERE …`（`SELECT` 后没列）→ Oracle 报 **`ORA-00936: 缺少表达式`**，模板也只有标题等框架。`dzgc_t` 有字段并不会自动给 gencpt 列。
- 这不是运行时 SQL 错了，是你需要给 FineReport 一份**显式列的数据集**（上一节），再把字段拖到版面上。
- 生成样板若覆盖同名 `.cpt`，只在覆盖前留一层 `.cpt.bak`；不会合并。**一旦人工画过模板，`.cpt` 就是独立资产**：重产前由模板设计者备份，确认当前 `dzgh_t` 与模板来源完整后，才在受控环境里点。不要拿“生成报表样板”当保存键，也不要用它验证 adzp188 是否保存。
- “生成报表元件(4gl)”不调用 gencpt，不更新已有 CPT；它可能重产/重建临时表，仍要先备份并协调好模板字段。

## 4. CPT 在哪里

生成的模板常见落点：

```text
<报表目录根> / <ZONE> / <模块小写> / <语言> / <模板代号>.cpt
```

FineReport viewlet 的完整逻辑路径常要带 `<ZONE>/`，比如 `<ZONE>/<模块小写>/zh_CN/<element>.cpt`。`<ZONE>` 由现场报表环境决定，不可从示例猜。多模板时，`gzis002`（模板代号）应与实际 `.cpt` 文件名（去掉 `.cpt`）对应；自动生成的默认模板通常就用 `<element>` 作模板代号。

FineReport 实际注册/模板路径对不上时报 `11300004 没有找到模板文件`，先查路径/语言/模块/ZONE，而不是改 T100 取数 SQL。

## 5. azzi360 / `gzis_t`：先查，别重复建

**重要：对 `_fNN` FR 报表元件，adzp188 点“生成报表元件(4gl)”（`comp_save`）时通常会顺手建默认的运行模板登记；只点“保存底稿”不会。** 先查再动，不要照着旧流程直接让用户在 azzi360 手新增第二条。

```sql
SELECT gzisstus,gzis000,gzis001,gzis002,gzis003,gzis004,gzis005,
       gzis006,gzis011,gzis012
  FROM gzis_t
 WHERE gzis001 = '<element>'
 ORDER BY gzis002, gzis003, gzis004, gzis005;
```

实查常见自动默认行（以现场为准）：`gzisstus='Y'`、`gzis001='<element>'`、`gzis002='<element>'`、`gzis003='c'` 或 `'s'`（随环境归属）、`gzis004=gzis005='default'`、`gzis006='Y'`、`gzis011='1'`（汇整式）、`gzis012='N'`。`gzis000` 是系统生成的 UUID，不用手输；审计列也由界面维护。
`gzis011` 自动行常是 1；`azzi360` 新增路径的界面默认可能是 2（一般式），不要把手动默认值直接套给 f01。`gzis012` 只有在需求确为多页签时才设 Y。

### 5.1 需要补登记/多模板时

- **只在查无有效行，或需求确需不同用户/角色/默认模板时，才动 `gzis_t`**。能用自动默认行完成的第一张模板，不要再造一条；重复/冲突的默认行会让选模板结果变复杂。
- 在某些版本，`azzi360` 手动新增校验要求存在 `gzzz001=gzis001 AND gzzz002='azzp360'` 的报表作业；`_fNN` 元件通常没有这种作业，手工新增可能被拦住。**不要把这个路径当作 FR 的必经步骤或硬绕校验**；以现场顾问确认的可维护入口为准，必要时由有权限的人在备份后按受控流程处理。技能不提供对 `gzis_t` 的无确认写 SQL。
- 多模板时，每条 `gzis002` 必须对应一个真实保存的 `.cpt`；不要只加登记没有文件。区分配置：`gzis003` 客制/标准、`gzis004` 角色、`gzis005` 用户、`gzis006` 默认。

### 5.2 运行选模板规则（`cl_fr_view`，了解即可）

1. 对同一 `gzis001`，若存在任一启用的客制模板（`gzis003` 为 `c`/`Y`），只从客制中选；否则从标准 (`s`/`x`/`N`) 中选。**有客制会排除标准，即使标准是 default**。
2. 三个候选查询依次追加：当前用户行 → 角色行 → `default/default` 行；每个查询内按 `gzis006 DESC, gzis002` 排序。`gzis006='Y'` 是组内靠前/选择窗首行，**不是自动唯一选中**。
3. 汇总候选 >1 个会弹出模板选择窗；=1 直接用；=0 报 `azz-00451`。建议全局行 `default/default`，用户行 `gzis005=<user>, gzis004='default'`，角色行 `gzis004=<role>, gzis005='default'`，避免同一行同时命中多组查询造成重复候选。
4. 运行成功后才会真正生成访问 URL/验证码；未选到模板就没走到这一步。不要绕过权限或改别处字段“让它显示”。

`gzis011=1` 与“0 行不打开”的旧说法需要谨慎：源码里只有 `g_template` 非空的特定路径才在打开前统计本次行数；普通 f01 路径通常不设置 `g_template`，所以 `ERROR:There is no data!` 不能简单归因于 `gzis011=1`。是否无数据，以本次 `fr_sessionid/fr_timestamp` 的临时表行数和数据集条件为准。

## 6. 完成检查

- [ ] 临时表已由生成程序产生（不是手工建）；实际列序/类型与列清单一致。
- [ ] 数据交接卡已给，数据集使用显式列清单；两参数都绑定且格式正确。
- [ ] `.cpt` 已保存到正确 viewlet 路径；中文别名若使用，模板绑定已经切到别名并重新预览。
- [ ] 先查 `gzis_t`：有有效自动登记（或确需的手工登记），模板代号匹配实际 `.cpt`；未重复造默认行。
- [ ] 以目标用户/角色实际运行，能看到**本次**会话的数据；不是上一次会话/旧模板。
- [ ] 如果用了自动生成样板，已确认 `dzgh_t` 完整、已备份原 `.cpt`；没把自动覆盖当保存。
