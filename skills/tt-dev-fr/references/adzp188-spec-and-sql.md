# adzp188：FR 规格、批量 SQL 与验收

adzp188 是 T100 的报表元件设计器（不是 FineReport 设计器）。它保存设计输入，再由“生成报表元件(4gl)”生成/保留报表取数程序和临时表。本手册只走 **FR 报表元件**（`_fNN`）的路线。

> 先读主技能的 FR 蓝图和阶段卡。这里的查询都只读；**新增 SQL 由用户或有写权限的人在已确认的维护窗口执行，Agent 不执行写库。**

## 1. 先看五张底表与作用域键

| 表 | 用途 | 主键 / 作用域 |
|---|---|---|
| `dzga_t` | 报表元件设计主档（头部） | `dzga001` 元件号 + `dzga002` 版次 + `dzga006` 归属标识 |
| `dzgi_t` | 资料表顺序（第一张是主表） | `dzgi001` + `dzgi002` + `dzgi003` + `dzgi006` |
| `dzgc_t` | 输出字段顺序 | `dzgc001` + `dzgc002` + `dzgc003` + `dzgc009` |
| `dzgd_t` | 自订字段定义 | `dzgd001` + `dzgd002` + `dzgd003` + `dzgd008` |
| `dzgj_t` | 参数清单（通常保留 `tm.wc`） | `dzgj001` + `dzgj002` + `dzgj003` + `dzgj008` |

**真正常用的作用域条件 = 元件号 + 版次 + 归属标识**（例如 `dzgc001='<code>' AND dzgc002=<ver> AND dzgc009='<flag>'`）。`dzga005/dzgi005/dzgc008/dzgd007/dzgj007` 是“客户编号”类字段，来自环境 `g_cust`，**不是登录用户，也不是标准/客制标识**；不要从别处照抄。`dzga006/dzgi006/dzgc009/dzgd008/dzgj008` 才是“客制/标准”归属标识 `g_code_ide`，本库常见 `c`/`s`。

版次不要默认 1。`adzp188` 的版次取当前代码版次；先查 `dzga_t` 当前记录（或对应程序版本材料），再决定 `version`。头部/客制标志只需读取，不要手工造新版次。

### 1.1 `dzga_t`（头部，正常由 UI 保存产生）

| 列 | 含义 / 取值 |
|---|---|
| `dzga001` / `dzga002` | 报表元件号 / 版次 |
| `dzga003` | 报表工具：**FR=`3`**。字典旧备注只写 GR/XtraGrid，不能据此判断 FR |
| `dzga004` | 报表类型：**FR 新档=`2`（明细）**；存量个别旧数据例外，不照抄 |
| `dzga005` | 客户编号（`g_cust`，环境/产品别值；来源是本条头部，不要写死到技能模板） |
| `dzga006` | 归属标识（`g_code_ide`；本库常见 `c`/`s`） |
| `dzgastus` | 状态 `Y` 有效（新档自动） |
| `dzgaownid/owndp`, `dzgacrtid/crtdp/crtdt`, `dzgamodid/moddt` | 拥有者/建立者/修改者等审计列。由 UI 写；后台补数据不要伪造成某个人，沿用已保存头部只做只读校验 |

FR 分支：`gzde_t.gzde006='3'` 时，adzp188 会选 `dzga003='3'`，新建为 `dzga004='2'`。没有头部时，不靠一段硬编码 INSERT 造头部加临时表——先让用户由 azzi901/设计器流程产生并保存。

### 1.2 `dzgi_t`（资料表）

| 列 | 取值 |
|---|---|
| `dzgi003` | 序号，**从 1 连续；序号 1 必须主表** |
| `dzgi004` | 实体表编号，如 `<main_table>` |
| `dzgi005` / `dzgi006` | 从同一头部复制 `dzga005` / `dzga006` |

资料表只列主表及**普通输出字段直接来自的表**；最终 SQL 里的纯 JOIN 辅助表（取说明、人员等）可以不列在 adzp188 里，由取数代码处理。不要把 `FR_SESSIONID/FR_TIMESTAMP` 或临时表放进资料表。

### 1.3 `dzgc_t`（字段页签；**顺序就是临时表业务列顺序**）

| 列 | 取值 |
|---|---|
| `dzgc003` | 序号，从 1 连续，按蓝图输出顺序 |
| `dzgc004` | 字段变量名：普通字段=来源字段名（不带表前缀）；自订字段=`l_` 开头的编号 |
| `dzgc005` | 处理类型：`1`=Both（萃取/演算+印出），`2`=仅萃取，`3`=仅印出。**FR 统一用 `1`**；不要用 2/3 赌生成结果 |
| `dzgc006` | `N`=普通字段，`Y`=自订字段 |
| `dzgc007` | 普通字段=来源表/别名（本技能简单规格直接用真实表编号）；自订字段=型态参照表的编号（常用 `type_t`） |
| `dzgc008` / `dzgc009` | 从同一头部复制 `dzga005` / `dzga006` |

**FR 临时表第一、二列固定是 `FR_SESSIONID VARCHAR2(255)`、`FR_TIMESTAMP TIMESTAMP(0)`，由系统加；`dzgc003=1` 的业务字段实际落在临时表第 3 列。** 不要把这两列写进 `dzgc_t`，也不要自己建一张同名临时表。

### 1.4 `dzgd_t`（自订字段定义）与 `dzgj_t`（参数）

| 表.列 | 取值 |
|---|---|
| `dzgd003` | `l_` 开头的编号（**≤30 字符**，小写字母/数字/下划线）；必须与 `dzgc004` 同值、并有一条 `dzgc_t`（`dzgc006='Y'`） |
| `dzgd004` | **型态参照的 `表.字段`**，不是 SQL 类型名。常用 `type_t.chr100`、`type_t.chr500`、`type_t.num20_6`、`type_t.dat`；也可以参照真实业务表字段。先核对环境 `type_t` 的列，常见字符 `chr...`、数值 `num...`、日期 `dat` |
| `dzgd005` | 字段说明/显示名，≤80。字段列表与自动 CPT 列标题会用到 |
| `dzgd006` | 数据值/公式（varchar2 2000）。Agent 将用 `_fNN` 加值点写最终表达式时，用默认文本 **`NULL`**（数据库里是字符串 `'NULL'`，不是 SQL NULL）占位；若确实用生成器公式，再写它能解析的简单表达式。不要把中文说明或 SQL `SELECT` 放这里 |
| `dzgd007/008` | 从头部复制 `dzga005/006` |
| `dzgj004/005/006` | 常规参数：`tm.wc`、`0`（STRING）、`where condition`；`dzgj003` 参数序号通常 1；`dzgj007/008` 同上复制 |

`dzgi/dzgc/dzgd` 的 `dzgi005/dzgc008/dzgd007` 必须等于该头部的 `dzga005`；`dzgi006/dzgc009/dzgd008` 必须等于 `dzga006`。后台 SQL 用 `INSERT ... SELECT FROM dzga_t` 直接复制这些列，比在脚本里写死可靠。

## 2. 给用户的规格清单（Agent 必须先给这份清单）

在给任何 SQL 之前，把蓝图细化成可直接粘贴的清单：

```markdown
### `<code>` adzp188 规格（FR，版次 <ver>，归属 <flag>）

资料表（顺序）：
1. `<main_table>` — 主表
2. `<lookup_table>` — 只用于普通字段 `<field>` 的说明/名称
（最终 SQL 的辅助 JOIN 表：`<helper1>`、… 可不在 adzp188 列出）

字段：
| # | 变量/临时表列 | 显示名 | 普通/自订 | 来源表 | 型态参考（自订填） | 备注 |
|---:|---|---|---|---|---|---|
| 1 | `<col1>` | … | 普通 | `<main_table>` | — | … |
| 2 | `<col2>` | … | 自订 `l_…` | `type_t` | `chr30`/`num20_6`/… | AI 最终 SQL 负责取值 |
…

自订字段定义（精确值）：
| 字段编号 | 型态参考 | 说明 | 生成器公式占位 |
|---|---|---|---|
| `<l_…>` | `type_t.<col>` | … | `NULL` |

参数：`tm.wc`（STRING，where condition），保留。
不填：链接/筛选/排序/版面排版（除非蓝图另有明确要求）。
完成后只点：保存底稿 → 生成报表元件(4gl)；不要默认生成报表样板。
```

规则：

- 字段顺序以用户要显示的顺序/临时表顺序为准；**普通字段来源必须是 `dzgi_t` 中的表**（本技能生成器强制这个简单模型）。
- 一般输出只需要字段表；隐藏的原码/辅助说明列若也要写入临时表，照样按顺序列为普通/自订字段。最终版面上是否隐藏由 FineReport 模板决定。
- 自定义说明、翻译、合计列等：建议作为 `l_...` 自订字段加入，`dzgd006='NULL'`，由 AI 的最终 SELECT 写表达式。**不要依赖 `dzgd006` 里写复杂 SQL 公式**；gen 解析有它自己的规则，复杂逻辑放在 `_fNN` 的加值点。
- 只选择真正需要的直接来源表；不要为了“以后可能用”塞满所有表；不要把最终 SQL 的临时表/辅助视图当通用资料表。
- 若某个自订输出无法用常见 `type_t` 型态容纳，先用环境 `type_t`/业务字段的实际参照；不得凭感觉编造 `type_t.xyz`。

## 3. 更省事：让生成器产出可复核的新增 SQL

技能自带 [adzp188_sql.py](../scripts/adzp188_sql.py) 与 [示例 JSON](adzp188-spec.example.json)。Agent 把**已确认的蓝图**先写成 JSON，再生成 SQL；不要让用户从零手打。

1. 在 `tt-dev` 工作区（或任务目录）写 `notes/adzp188-spec.json`。**JSON 里的编号/表/字段必须是已经查证的真实名称；示例的 `demor001_f01/demoa_t` 全是虚构占位。**
2. 必填键：

   ```json
   {
     "code": "<报表元件号>",
     "version": 0,
     "custom_flag": "<dzga006 的 c/s>",
     "tables": ["<主表>", "<普通字段来源表>"],
     "custom_fields": [
       {"name": "l_demo_name", "description": "显示名", "type": "type_t.chr100", "formula": "NULL"}
     ],
     "fields": [
       {"name": "<普通字段变量>", "table": "<主表>"},
       {"name": "l_demo_name"},
       {"name": "<另一普通字段>", "table": "<来源表>"}
     ],
     "notes": "自由备注，可省"
   }
   ```

   `version` 要把上面的 0 改成当前实际版次；`custom_flag` 也必须来自该元件真实头部。`custom_fields[].type` 写 `type_t.<列>`（如 `chr100`、`num20_6`、`dat`）或真实 `表.字段`；只写 `chr100` 时脚本按 `type_t.chr100`。`fields[]` 的顺序就是业务列顺序；`custom_fields` 中定义的字段必须按其输出位置出现在 `fields[]`（只写 `name`），普通字段要 `table`，且该表必须在 `tables` 中。
3. 生成（Python 3；`python` 不可用时用现场的 Python3 路径）：

   ```powershell
   # 在任务工作区里；<技能目录> 换成当前 tt-dev-fr 的实际目录
   python "<技能目录>/scripts/adzp188_sql.py" "notes/adzp188-spec.json" --out "notes/adzp188-fill.sql"
   ```

   默认绝不生成 `DELETE`。如果 [0] 只读核对发现三张子表**不是 0 笔**，先停：可能已有人工配置或这是改已有规格。旧草稿只有确认可覆盖并且已备份时，才用 `--replace` 再生成（它只删 `<code>/<version>/<flag>` 的 `dzgi_t/dzgc_t/dzgd_t`，**不会且不能**帮着改业务数据/临时表；仍要重开设计器）。`--replace` **不是 UI 的整组重建**：它不清 `dzgb/dzge/dzgf/dzgh/dzgj`；如果这些链接/筛选/排版/参数子表已有内容，或有已设计 CPT，就停手改走 UI/顾问协助，别把 `--replace` 当修复已有规格的通用手段。
4. 打开 `notes/adzp188-fill.sql` 复核：头部应 1 笔且 FR；`dzgi/dzgc/dzgd` 预期全 0；脚本只 INSERT 这三张子表，头部 `dzga_t` 和参数 `dzgj_t` 不动；所有子表的客户编号/归属从本头部复制，不硬编码环境客户值、工号或时间。**默认程序只应补空规格，不重插已投入使用的规格。**

### 3.1 生成 SQL 的形状（不想用脚本时照此拼）

```sql
-- 头部只读锁定（flag 用实际值）
SELECT dzga001, dzga002, dzga003, dzga004, dzga005, dzga006, dzgastus
  FROM dzga_t
 WHERE dzga001 = '<code>' AND dzga002 = <ver> AND dzga006 = '<flag>';

-- 资料表：顺序 1 起，主表第一；头部值用 SELECT 复制
INSERT INTO dzgi_t (dzgi001,dzgi002,dzgi003,dzgi004,dzgi005,dzgi006)
SELECT h.dzga001, h.dzga002, 1, '<main_table>', h.dzga005, h.dzga006
  FROM dzga_t h
 WHERE h.dzga001='<code>' AND h.dzga002=<ver> AND h.dzga006='<flag>';

-- 普通字段：field_order=1..N；Both=1；普通=N；来源表/别名
INSERT INTO dzgc_t (dzgc001,dzgc002,dzgc003,dzgc004,dzgc005,dzgc006,dzgc007,dzgc008,dzgc009)
SELECT h.dzga001, h.dzga002, 1, '<field_name>', '1', 'N', '<source_table>', h.dzga005, h.dzga006
  FROM dzga_t h
 WHERE h.dzga001='<code>' AND h.dzga002=<ver> AND h.dzga006='<flag>';

-- 自订字段定义：先 dzgd，再在 dzgc 的对应位置放一行 006='Y', 007='type_t'
INSERT INTO dzgd_t (dzgd001,dzgd002,dzgd003,dzgd004,dzgd005,dzgd006,dzgd007,dzgd008)
SELECT h.dzga001, h.dzga002, 'l_demo_name', 'type_t.chr100', '显示名', 'NULL', h.dzga005, h.dzga006
  FROM dzga_t h
 WHERE h.dzga001='<code>' AND h.dzga002=<ver> AND h.dzga006='<flag>';

INSERT INTO dzgc_t (dzgc001,dzgc002,dzgc003,dzgc004,dzgc005,dzgc006,dzgc007,dzgc008,dzgc009)
SELECT h.dzga001, h.dzga002, 2, 'l_demo_name', '1', 'Y', 'type_t', h.dzga005, h.dzga006
  FROM dzga_t h
 WHERE h.dzga001='<code>' AND h.dzga002=<ver> AND h.dzga006='<flag>';
```

注意：

- `dzgd_t` **没有排序字段**；显示顺序只看 `dzgc003`。自订字段需要在 `fields` 的对应位置出现，才能进入临时表。
- `dzgi003/dzgc003` 必须连续，字段变量不能重名；每个 `dzgc.dzgc006='Y'` 都要有同键同字段的 `dzgd_t`。
- 同一元件/版次可能存在别的归属（`flag`）规格，所有查询/写入都要带归属；不要用元件号一把清。
- 不要手工 `INSERT` 临时表，也不要为了让数据“对”起来改业务表。临时表由生成链维护；重产若发现列结构变化会重建（DROP 后 CREATE）该临时表，**已有会话数据会清空**。不要在有人使用的窗口随意重产。

## 4. 执行、重开、生成与验收

### 4.1 顺序

1. 在 `adzp188` 查到该元件并**保存底稿**。确认参数页有 `tm.wc`、`dzga_t` 头部与 `dzgj_t` 已落库；不要在旧窗口里等着粘贴 SQL。**如果头部都没有，先完成 azzi901/设计器迁出再由 UI 建头，不要盲写头部。**
2. **关闭该元件的 adzp188 窗口**（以免内存旧列表稍后覆盖数据库）。备份目标规格（至少只读导出这五张表的相关行）。
3. 用户在自己的 Oracle 客户端执行 `adzp188-fill.sql`：先看头部/笔数核对；执行三条子表的 INSERT；看变更后计数/顺序；核对无误才 `COMMIT`，异常 `ROLLBACK`。Agent 不跑写 SQL。执行后必须**关掉重开 adzp188** 重新载入。
4. 用户在设计器/作业里确认表、字段、自订字段、参数都看得到；再点 **“保存底稿” → “生成报表元件(4gl)”**，等成功提示。不要右键默认选“生成报表样板”。
5. 生成 4gl 后查临时表实际列，再反馈给 Agent；Agent 检查 `g_sql` 与字段顺序，开始/继续写 `_fNN` 取数。

> `adzp188` 的正常保存会按“元件+版次+归属”整组删除后重插 `dzgi/dzgc/dzgd/dzgj` 等子表（由画面内存的当前列表）。若不重开就继续操作旧窗口，它可能把刚 SQL 写入的列表删回旧状态。重开后核对一致再保存/生成。

### 4.2 只读验收 SQL

```sql
-- 0. 元件是 FR
SELECT gzde001,gzde002,gzde003,gzde004,gzde005,gzde006,gzde008,gzdestus
  FROM gzde_t WHERE gzde001 = '<code>';

-- 1. 头部与归属
SELECT dzgastus,dzga001,dzga002,dzga003,dzga004,dzga005,dzga006
  FROM dzga_t
 WHERE dzga001 = '<code>' AND dzga002 = <ver> AND dzga006 = '<flag>';

-- 2. 资料表顺序
SELECT dzgi003,dzgi004
  FROM dzgi_t
 WHERE dzgi001 = '<code>' AND dzgi002 = <ver> AND dzgi006 = '<flag>'
 ORDER BY dzgi003;

-- 3. 字段顺序与自订配对
SELECT c.dzgc003,c.dzgc004,c.dzgc005,c.dzgc006,c.dzgc007,
       d.dzgd004,d.dzgd005,d.dzgd006
  FROM dzgc_t c
  LEFT JOIN dzgd_t d ON d.dzgd001=c.dzgc001 AND d.dzgd002=c.dzgc002
                    AND d.dzgd003=c.dzgc004 AND d.dzgd008=c.dzgc009
 WHERE c.dzgc001='<code>' AND c.dzgc002=<ver> AND c.dzgc009='<flag>'
 ORDER BY c.dzgc003;

-- 4. 参数（最后一行应有 tm.wc / 0 / where condition）
SELECT dzgj003,dzgj004,dzgj005,dzgj006
  FROM dzgj_t
 WHERE dzgj001='<code>' AND dzgj002=<ver> AND dzgj008='<flag>'
 ORDER BY dzgj003;

-- 5. 临时表实际列（owner 用生成程序 g_rep_db 的实际值；常见 DSREPT）
SELECT column_id,column_name,data_type,data_length,data_precision,data_scale,nullable
  FROM all_tab_columns
 WHERE owner = UPPER('<schema>') AND table_name = UPPER('<code>_t')
 ORDER BY column_id;

-- 6. 生成后的队列声明与约束（只读检查生成程序/工作区）
-- g_sql = fr_sessionid.gzgh_t.gzgh013,fr_timestamp.gzgh_t.gzgh007,<业务字段...>
-- 与临时表按 column_id 1..N 对照；运行期 _chk_reptable 只校验，不帮你建/改表。
```

期望：头部 `dzga003='3'`、`dzga004='2'`；资料表第一项是主表；`dzgc005` 全为 `1`；`dzgc006='Y'` 的行都能配对 `dzgd`；`tm.wc` 存在；临时表 1/2 列是 `FR_SESSIONID VARCHAR(255)`/`FR_TIMESTAMP TIMESTAMP(0)`，业务列从 3 起与清单同序同型。

### 4.3 常见异常的判断

| 现象 | 判断/动作 |
|---|---|
| SQL 运行后 `adzp188` 还是旧清单 | 没关/重开窗口；重开载入，别再在旧窗口直接点保存 |
| 字段数少/多、类型对但值错 | 先对照 `dzgc003` 顺序、`dzgc006` 普通/自订、`dzgc007` 来源表；再对照 `g_sql` 与临时表按位置 |
| 生成后报 `lib-00438` | 临时表与 `g_sql` 的列数/列名/顺序/类型不符。回 adzp188 修规格并重产；不要改临时表糊过去 |
| 生成后 `ORA-00936: 缺少表达式`（预览时） | 这是自动 CPT 的 SELECT 没列清单：`dzgh_t` 没排版明细，或者版本/客制键不匹配。按数据交接卡在 FineReport 手工建显式列数据集；不要重复用“生成报表样板”盖掉已画模板 |
| 字段重产之后原本有数据没了 | 生成链检测到结构变化会 DROP+CREATE 临时表。需重新试跑；已有用数期间避免重产，先备份/协调 CPT 数据绑定 |
| 找不到“自订字段”或类型 | 确认先建 `dzgd_t` 定义；`dzgc006='Y'` 与 `dzgc004` 对齐；`dzgd004` 用有效 `表.字段` 参照而不是 SQL 类型名 |
| 资料表顺序/首表不对 | `dzgi003` 从 1 连续且主表在第 1 行；`g_from` 默认/主表标记与 `cl_sql_add_filter` 入参用主表原名 |

## 5. `adzp188` 生成的边界

- **保存底稿**：只保存设计输入，**不会**自动建 `gzis_t` 默认登记（`g_stus='draft_save'`）。
- **生成报表元件(4gl)**：重新产/编译报表取数程序，必要时重建临时表；它会以 `comp_save` 触发保存，在这个 `comp_save` 分支里若尚无默认登记，才会自动补建一条 `gzis_t`（默认 `default/default`，`gzis011=1` 汇整式、`gzis012=N`；不推荐的“生成报表样板”同样走 comp_save，也可能补建）。这不是已发布 CPT，也不代表模板存在。**不调用 CPT 生成**（不重产样板），但会改变代码/临时表结构，修改前照样要有备份/授权。
- **生成报表样板**：还会按 `dzgh_t` 生成并覆盖初始 `.cpt`（只留一层 `.bak`），并从内存排版重建 `dzgh_t`。若未在 adzp188 排版，`dzgh_t` 为空，自动 CPT 只有固定框架而没有明细列；它仍会在生成动作中重新执行 4gl/临时表链。所以**不要拿它做保存键**；要重建先明确确认、备份 `.cpt`、在受控窗口做。

**不要手动创建/改临时表来绕过生成**。临时表归属、列序、类型是生成器与 `_chk_reptable` 的契约，由 adzp188/r.c 生成链负责。

---

以上行为来自当前源码镜像的 adzp188、sadzp188_tab、sadzp188_gencpt、adzp151、cl_fr 及实库只读核对；不同 T100 版本/客制版次的界面文字、少数默认可能不同。实际以用户环境的当前骨架、生成程序与只读结果为最终依据。
