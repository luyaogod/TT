# 入口报表程序、SCC 路由与 azzi988 挂打印

FR 报表有两层入口，不要混成一层：

- **数据准备层**：报表元件 `<element>_fNN`（azzi901 / adzp188 / 临时表 / FineReport 模板登记）。
- **报表入口层**：R 类报表主程序/作业 `<entry_r>`，负责查询条件、选哪个打印、把条件传给 `_fNN`；业务单据的“打印”按钮则由 azzi988 指向这个 R 报表作业。

本手册中 `<...>` 都是占位，不能原样复制；SCC 号、字段名、默认值、add-point 是否存在都必须在当前环境确认。

## 1. 建 R 入口与报表元件的正确顺序

| 步骤 | 做什么 | 说明/证据 |
|---|---|---|
| 1 | `azzi900` 建程序基本数据（目标 R 主程序） | 写 `gzza_t`。程序编号第 4 码决定类别，`r` → `R`（报表作业）；前 3 码带出模块。不是在这里建 `_fNN` |
| 2 | `azzi910` 建作业基本数据（目标报表作业） | 写 `gzzz_t`。先要有 azzi900 的程序；程序号已存在时可同号带出作业→程序。目标须启用（`gzzzstus='Y'`），azzi988 才能选 |
| 3 | 在 T100 设计器签出目标 R 主程序 | `adzp270` 需要目标已签出；也会给你可改代码的入口 |
| 4 | 需要时 `adzp270` 复制最接近的标准 R 程序/规格 | 只是复制入口，**目标必须已由 azzi900 建好并签出**；它不建 `_fNN`，也不用于 X/G 报表元件的复制 |
| 5 | `azzi901` 建 `<entry_r>_f01`（以及多模板时的 `_f02`…）并签出 | `_fNN` 是 FR 报表元件，走独立的一套；不要用 adzp270 复制 |
| 6 | `adzp188` 做每张 `_fNN` 的规格、生成代码/临时表 | 详见 [adzp188 手册](adzp188-spec-and-sql.md) |

不一定都要从零建：环境里已有标准 R 程序可直接复制就省掉部分配置；只有纯后端/现有报表改 SQL 则跳过入口。**`azzi900/azzi910` 和设计器/`adzp270` 的前置关系，以用户环境规程为准；顺序不能反过来让 adzp270 去复制未建目标。**

## 2. `_fNN` 的调用契约

生成的 FR 数据准备程序通常是：

```4gl
PUBLIC FUNCTION <element>_fNN(p_arg1) RETURNS ()
  # p_arg1: tm.wc where condition
  LET tm.wc = p_arg1
  IF cl_null(tm.wc) THEN LET tm.wc = " 1=1 " END IF
  ...
  # sel_prep 生成 SQL；ins_data 写临时表；rep_data → cl_fr_view()
END FUNCTION
```

入口程序应调用 **`CALL <element>_fNN(g_master.wc)`**（条件串作为唯一参数）。`_fNN` 没有第二个“模板类型”参数；不要在 adzp188 给 `_f01` 加一个 `tm.<route_field>` 参数，除非你确实重做其函数签名。FR 元件的编号后缀决定它是另一张报表：`_f01`、`_f02`… 各自有独立规格/程序/临时表。

## 3. 单模板：最小改法

入口 R 的 `process.pre_process` 原来若调用旧的标准打印元件，就**在原调用点**替换为 `CALL <element>_f01(g_master.wc)`。保留程序原有的：

- `g_master` 从查询画面/外部入口的组装与 `g_master.wc` 的条件串；
- 入口报表作业对 `g_master.wc` 追加的企业、据点、用户范围等条件；
- 失败处理、原有查询画面和调用时序。

就不需要 SCC、路由控件、`get_buffer`、`CASE`。如果旧程序自己还有其他处理，先读当前生成骨架再替换。

## 4. 多模板：一个入口，按 SCC 路由到多个 `_fNN`

适用：同一入口需要在多个打印模板/报表类型之间选，例如 `<SCC_VALUE_1>` → `<element>_f01`、`<SCC_VALUE_2>` → `<element>_f02`。**这表示多个取数程序/临时表**；与“同一个 `_fNN` 下 FineReport 有多张 `.cpt`”不同，后者由 `cl_fr_view` / `gzis_t` 选。

### 4.1 素材先做

1. 用 `tt-dev-flow` 评估，在 `azzi600` 申请/新增一个报表路由用的 SCC 分类码 `<scc_code>`（**不要照抄其它项目的固定号**；先查环境可用值，由用户建立）。值 `<SCC_VALUE_1>`、`<SCC_VALUE_2>`…各自有说明，且值会后续扩展。
2. 每个值对应的 `<element>_fNN` 都要先有 azzi901、adzp188 规格、临时表、CPT；不是只在 CASE 写分支。
3. 由**用户在 T100 设计器的入口规格（`.tzs`）**给入口查询画面加一个下拉控件 `<route_field>`（绑定 SCC 或由代码设 SCC 后提供取值），显示名如“打印类型”。**Agent 不改 `.tzs`；仅改 tzc 不会凭空多出一个可见控件。** 字段必须有相应用户环境可用的型态定义（具体 `type_t.chrN` 等从画面/规格确认，不是通用值）。
4. 控件做好后重新迁出/生成该入口程序。

### 4.2 代码分工（常见 add-point，名称以实际骨架为准）

| 位置（常见名） | 做什么 | 注意 |
|---|---|---|
| `init.init` | 绑定 SCC：`CALL cl_set_combo_scc("<route_field>", "<scc_code>")`；给 `g_master.<route_field>` 无值时补默认 `<default_value>` | 默认值必须是该 SCC 的合法值，对应默认 `_f01`。查询画面重新进入/清屏可能重置，不能只在这里兜底 |
| 用户规格 / dialog | 入口查询画面显示控件；若原 `CONSTRUCT BY NAME g_master.wc ON …` 的固定字段清单不含该控件，用户必须也已把控件加入可见规格。旧模板常需要另加 `INPUT BY NAME g_master.<route_field> … END INPUT` 到同一 DIALOG，让 SCC 控件真正参与输入 | 只有规格控件、没有 dialog 的 `INPUT`，用户可能看得到但值不会进这条读取链；只有 `INPUT` 没有规格控件也不行。`INPUT` 只应放在实际可编辑的加点，是否可放在 `ui_dialog.more_input` 先查当前工作区点位/模板版次。`ATTRIBUTE` 依模板，不机械抄 |
| `get_buffer.others`（或其他 dialog→master 同步点） | `LET g_master.<route_field> = p_dialog.getFieldBuffer('<route_field>')` | dialog 常是 UNBUFFERED；不把控件值取回 master，init 默认或用户选的值可能丢失。字段名和取值语法以实际模板为准 |
| `process.pre_process` | 调用 `_fNN` 前再检查一次空值 → 默认；然后 `CASE g_master.<route_field> WHEN "<SCC_VALUE_1>" CALL <element>_f01(g_master.wc) WHEN "<SCC_VALUE_2>" CALL <element>_f02(g_master.wc) OTHERWISE … END CASE` | 用原程序拼好的 `g_master.wc`（包括企业/据点上下文）；不要丢掉外部传入的条件。`OTHERWISE` 明确报错或回退默认，不要静默什么都不调用。CASE 分支与 SCC 值必须一一对应 |

**关于 `INPUT` 的证据边界**：在一个已知模板中采用过“在 `ui_dialog.more_input` 的同一 DIALOG 内加 `INPUT BY NAME g_master.<route_field> ATTRIBUTE(WITHOUT DEFAULTS) END INPUT`，配合规格控件”的写法；用户上传后此程序能打开，但未完成多模板/单据打印的实跑验证。此点位、属性、`can_edit` 约束会随模板/版本变化，不能当作所有 R 程序都适用；先读 `tt dev tzc points … --editable` 和实际 DIALOG 文本。若现有画面没有合适的可编辑位置，让用户在设计器中把控件做到规格能正常交互，不要靠解锁框架区段硬插。

源码/个案的通用形状（全是占位）：

```4gl
PRIVATE FUNCTION <entry_r>_process(ls_js) RETURNS ()
    ...
    IF cl_null(g_master.wc) THEN
        LET g_master.wc = " 1=1 "
    END IF
    # 这里保留/沿用原程序对企业、据点等条件串的拼接；变量名/写法按本程序
    ...
    IF cl_null(g_master.<route_field>) THEN
        LET g_master.<route_field> = "<default_value>"
    END IF
    CASE g_master.<route_field>
        WHEN "<SCC_VALUE_1>"
            CALL <element>_f01(g_master.wc)
        WHEN "<SCC_VALUE_2>"
            CALL <element>_f02(g_master.wc)
        OTHERWISE
            # 明确报错或回退默认分支
    END CASE
END FUNCTION
```

### 4.3 查询画面路由 ≠ 单据打印按钮路由

**一个入口有两类进入方式，必须分别验证。**

- 从入口报表作业的查询画面进入：用户选的 `<route_field>` 在 `g_master`，CASE 成立。
- 从业务单据的“打印/快速打印”由 azzi988 后台进入：不经过查询画面，不会自动把你在查询画面的下拉值填到 `<route_field>`。azzi988 生成代码传的是 `ls_js = g_rep_wc,"<gzah003>"` 一类文本，而且 `g_master.wc` 可能为空/被改写。若单据打印入口也要选模板，必须在 R 主程序实现**T 类/直接打印入口的兼容分支**。

实现方法：先读同环境已有、确实支持单据打印的 R 入口如何接收参数（在已支持的参考入口里观察到：在 `g_master.wc` 为空时按逗号拆 `ls_js`，第一段回填 wc、第二段作为选择值）。按当前框架解析，然后复用同样的 CASE 选 `_fNN`。不要只加 SCC 绑定/默认值就宣称单据打印可选模板。

- `azzi988.gzah003` 会拼在 `g_rep_wc` 后面形成 `ls_js`，它**不是**自动模板号、不是 SCC、不会自动成为 `g_master.<route_field>`。除非入口代码刻意按 T 类入口解析它，否则它只是条件串的一部分——默认应留空。误填非空可能让条件串多出 `,1`，导致后台打印 SQL 条件为 0 行或不对，甚至因解析失败走全量。**清空 `gzah003` → 保存 → 重查落库/生成 include**。
- 在没有 T 类兼容分支的入口，单据打印传入的文本不会自动变成路由值，可能只走默认 `_f01` 或被 `1=1` 放大成全量；**必须用单张单据实跑并查新会话只含该单号**，不能用整张单据列表的结果证明“带单号过滤”。
- 如果需求只要“单据打印直接出固定的一张报表”，单模板入口/azzi988 基本链路就够，别为未来扩展先加路由层。

## 5. azzi988：把入口报表挂到业务单据的打印按钮

azzi988（单据程序打印报表维护）写 `gzah_t`（单据程序打印的报表元件设置档，PK `gzah001+gzah005`）。它连接的是 `交易程序/作业 → 报表入口作业`，不是 `_fNN` 取数元件，也不是 FineReport 模板。

| 界面栏位 | 字段 | 正确填法/规则 |
|---|---|---|
| 单据程序 | `gzah001` | 交易程序编号（T 类程序，存在且启用）**不是报表号** |
| 序号 | `gzah005` | 系统新增取 MAX+1；这是选择窗返回的 `g_rep_type`，也是 CASE 的序号 |
| 单据作业 | `gzah006` | 当前交易程序下的作业编号（`gzzz001` + `gzzz002=gzah001`、状态 Y）。**常填成与交易程序同号的那个作业**，不是报表作业 |
| 报表作业 | `gzah002` | 真正要执行的 R 类报表作业编号（`gzzz_t` 存在/启用）。不是 `_fNN`，不是 FineReport 模板代号 |
| 报表作业参数 | `gzah008` | 以逗号分隔、每项单引号包的额外入参，只有 R 程序自己读时有用；通常留空 |
| 报表元件参数 | `gzah003` | 直接拼到 `g_rep_wc` 后面当 where 条件文字；**不是打印类型/模板/SCC**。通常留空；误填会改条件串（见 §4.3） |
| 默认样板 | `gzah007` | 只在同一交易程序/作业有**多条启用报表**时决定选择窗谁置顶/初始勾选；不会跳过选择窗，也不是 azzi360 的默认模板。只有一条时无选择作用 |
| 客制 / 状态 | `gzah004` / `gzahstus` | 按环境新增默认；状态 `Y` 才生效 |

### 5.1 填后验收（只读）

```sql
SELECT gzah001,gzah005,gzah006,gzah002,gzah003,gzah008,gzah007,gzah004,gzahstus
  FROM gzah_t
 WHERE gzah001 = '<交易程序>'
 ORDER BY gzah005;

SELECT gzzz001,gzzz002,gzzzstus
  FROM gzzz_t
 WHERE gzzz001 IN ('<交易程序>','<交易作业>','<报表入口作业>')
    OR gzzz002 = '<交易程序>';

SELECT gzza001,gzza002,gzza003,gzza011,gzzastus
  FROM gzza_t
 WHERE gzza001 IN ('<交易程序>','<报表入口作业>');
```

- `gzah006` 填成报表作业时，经常报 **`azz-00697`**（单据作业找不到挂在该单据程序下的作业）。正确做法是报表作业只填 `gzah002`；若 `gzah002` 报 **`azz-00698`**，是 R 报表作业没在 `gzzz_t` 登记/启用，回 azzi910。
- `gzah002` 的开窗按当前单据程序的模块筛 R 作业；跨模块的报表可能 F4 看不到，但手工输入能通过“是否启用”的校验。是否允许/是否应在同模块，按环境规范确认，不要因此误填单据作业。
- 保存后系统会重建 `com/inc/erp/<T模块>/<交易程序>_rep.4gl` 并调用 `r.c` 编译。**数据库有 `gzah_t` 行不代表编译成功**，也要检查生成的 include：单条有效配置时直接 `la_param.prog='<报表入口作业>'`；多条时走 `cl_exe_rep()` 选择窗。若你误填 `gzah003`，include 会出现 `LET ls_js = g_rep_wc,"<值>"` 的尾段；清空重存再核对。
- 保存后要真实从交易作业“打印”和“快速打印”分别验证。快速打印只是 actionid 不同，仍共用选择和范围；只有命中“直接送印”设置才走相应路径，不会换报表或绕过打印选择。

### 5.2 候选与默认

- 有效 `gzah_t`：该单据程序 + 当前单据作业范围，`gzahstus='Y'`。如果当前作业下有配置，就取这些；否则取该单据程序的所有启用行（`cl_exe_rep` 的行为）。
- **只有 1 条**有效配置：直接调用，不弹“请选择打印报表”。
- **多于 1 条**：弹选择窗；`gzah007='Y'` 的置顶/默认勾选，`gzah007` 不使窗口消失。`gzah005` 用于 `CASE` 映射到 `gzah002` 的 R 报表入口。
- 这些报表是 R 报表作业，不是 FineReport 模板；同一条 R 报表里还可以由 `_fNN` / azzi360 再选模板。三层选择各自独立。

## 6. 入口/路由改完后的验收

1. `azzi900/azzi910` 只读：`gzza_t` 的 R 类型/模块/状态；`gzzz_t` 的作业→程序/启用。
2. 入口规格控件：用户能打开并看到 `<route_field>`；实际 `.tsd/.4fd` 字段可见；`get_buffer` 值能回 `g_master`（查看/试跑）。
3. `tt-dev`：点内新代码 `verify`/`apply`/`deliver`；用户上传/编译实际成功（`apply` 不编译）。检查服务端 4gl/包生效版本。
4. 用默认值和另一个 SCC 值分别试跑：临时表新会话行数/单号/内容来自正确 `_fNN`；缺值回退默认。若无数据，别用猜的；看 `tm.wc`、条件、实际临时表。
5. 若挂了 azzi988：查 `gzah_t` 落库；确认 `gzah003` 空、`gzah006` 是交易作业、`gzah002` 是 R 入口；看新 include/编译；从**单张单据**的打印/快速打印发起，确认新会话只含这张单（不能用全量结果冒充筛选通过）。要验证多模板，还要分别从查询画面选不同值、以及单据打印选择路径（如已实现）试。

## 7. 容易误用的“现成经验”

- 不要照搬其它项目的 SCC 分类码、路由字段名、T 类选择变量名、控件类型参照等名称/值/类型；这些只在当时环境成立。
- 不要认为“让用户在 azzi360 加模板”能改变入口 R 选哪个 `_fNN`；它不是同一层。入口的 SCC CASE 选 `_fNN`；`gzis_t` 只在 `_fNN` 内部选 `.cpt`。
- 不要为了跑通删掉入口原有的 `g_master.wc` 条件拼接。从单据打印来时条件可能由 `ls_js` 传，先确认转化是否保留；`g_master.wc` 为空直接置 `1=1` 可能造成全量打印。
- 不要只凭“保存了 azzi988 / 包上传了 / 报表有一批数据”判完成；要同时证明数据范围、模板、入口三条链。没有实跑的部分在交付里写清。
