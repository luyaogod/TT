# T100 FR 打印/报表：端到端开发流程调研

> 2026-12-27。目的：把“从业务需求到可在单据打印按钮出报表”走通的开发路线、每层职责和源码约束集中到一处，供 TT 的技能维护和复核。
> 已区分的证据类型：**源码可证**、**只读现场实测**、**事项未验证**。实例名只在本文作为证据，不应成为通用技能中的必填值。

## 1. 流程总览

```text
业务需求（谁在何处、一行代表什么、输出列/过滤/几个模板）
   │
   ├─ ① 基础入口（可选，按需求）
   │    azzi900 建 R 主程序 gzza_t
   │      → azzi910 建报表作业 gzzz_t
   │      → 设计器签出目标 R 程序
   │      → 必要时 adzp270 从最接近的标准 R 程序复制规格/程序
   │
   ├─ ② FR 报表元件
   │    azzi901 建 <入口/所属报表>_fNN → 设计器签出
   │      → adzp188 保存底稿（头档/参数）
   │      → 补资料表/字段/自订字段（可批量 SQL）→ 生成报表元件(4gl)
   │      → 生成/校验 <元件>_t 临时表；可能有初始 gzis_t 登记
   │
   ├─ ③ 代码（tt-dev）
   │    入口 R：单模板替换原调用；多模板 SCC 下拉 + 路由 CASE
   │    _fNN：sel_prep.sql.before 覆盖 g_select/g_from/g_where
   │      → 写临时表 → cl_fr_view → FineReport
   │
   ├─ ④ FineReport 模板
   │    设计者建显式列的数据集（fr_sessionid/fr_timestamp）
   │      → 绘制 .cpt → 保存到报表目录 → 核对 gzis_t 模板登记
   │
   └─ ⑤ 业务单据打印（可选）
        azzi988：交易程序/交易作业 → 入口报表作业
          → 保存后重建 <交易程序>_rep.4gl → r.c 编译
          → 从单据作业「打印/快速打印」进入
```

入口 R 的查询画面与 azzi988 后台入口**不是同一条执行路径**（详见 §2.3），实现“多模板”前必须先问清从哪条路进入。

## 2. 入口与路由

### 2.1 基础数据：azzi900 → azzi910 → 签出 → adzp270

| 环节 | 源码结论 | 证据（`erp/azz/4gl/…` / `erp/adz/4gl/…`） |
|---|---|---|
| azzi900 | 只建程序基本数据 `gzza_t`。程序编号第 4 码决定类别，`r`→`R`；前 3 码带出模块；首码 `c/d/e`→`gzza011='c'` 等 | `azzi900.4gl:11735–11748,11644–11675,11765–11775,5917–5919` |
| azzi910 | 建作业 `gzzz_t`；要求所填程序已在 `gzza_t`；作业号=程序号可自动带出程序号；模块取程序前 3 码 | `azzi910.4gl:5564–5572,5732–5755,5510–5522` |
| adzp270 | 把**已有来源程序**的设计资料/程序复制给**已存在的目标程序**。目标须已签出且建构版次≤1；来源须有设计资料。之后清旧设计资料/文件、复制设计并 `r.c3` 重产 `.tgl/.4gl`、编译 | `adzp270.4gl:2928–2936,2440–2476,2309–2331,2991–3325,3234–3248` |
| 与 `_fNN` 的边界 | `_fNN` 不是 adzp270 的复制对象；报表元件走 azzi901 → 设计器签出 → adzp188 | `adzp270.42s` 的作业说明；§3 |

实际操作中如果从零建 R 主程序，顺序是 **azzi900 先程序 → azzi910 后作业 → 目标签出 → adzp270**。`azzi910` 只在作业号与程序号相同时自动带出程序号，不能由此认为两者必须永远相同。

### 2.2 入口 → `_fNN`：单模板与多模板

- `_fNN` 的公开接口是生成器产出的 `PUBLIC FUNCTION <code>_fNN(p_arg1)`：`p_arg1` 赋给 `tm.wc`（where condition），空则 `" 1=1"`。**只有一个参数；没有 frtype/模板类型参数。**（FR 生成骨架的 `main`；实例工作区 `prog.full.4gl` 77–106 可复核）
- 单模板：在入口的 `process.pre_process` 原调用点改成 `CALL <code>_f01(g_master.wc)`。保留原程序组装的条件/企业/据点等；`g_master.wc` 由查询画面的 `CONSTRUCT BY NAME g_master.wc ON …` 形成。
- 多模板（查询画面入口）：
  1. 在 `azzi600` 建/分配一个路由用 SCC 分类码；每个值对应一张 `_fNN`；
  2. 由用户在 T100 设计器的入口 `.tzs` 规格加下拉控件；
  3. 代码在 `init` 绑定 SCC（`cl_set_combo_scc`）并设默认；在 dialog 通过合适的 `INPUT BY NAME`/现有结构读出控件值并在 `get_buffer` 回填 `g_master`；在 `process.pre_process` 判空兜底后 `CASE` 调对应 `_fNN`。
- 常见坑：
  - 只把控件放进 `.tzs` 但原 `CONSTRUCT`/dialog 不处理它，值不会自然进入 `g_master`；只有代码加 `INPUT` 而无规格控件也不行。
  - `qbeclear` 可能 `INITIALIZE g_master.* TO NULL`；仅 `init` 赋默认不够，**路由前要再次兜底**。
  - `CASE` 建议明确 `OTHERWISE` 报错/回退；本次案例 `CASE` 只有 `WHEN "1"` 无 otherwise，是具体实现缺陷，不能当通用模板。
  - 具体 add-point 名、`INPUT` 能否放在某点、`ATTRIBUTE`、控件是否可编辑，会随模板版式变；需要读当前 `.tap/.tgl/.4gl` 和实际点位。**不能照抄个案字段名/SCC 编号/值。**
  - 新增 SCC 分类或控件属于素材/画面变更，先走 `tt-dev-flow`；Agent 不直接改 `.tzs`。
- 多模板不是“同一个 `_fNN` 的多个 CPT”：前者是多个取数程序/临时表，由入口代码 `CASE` 选择；后者是同一 `_fNN` 的 `cl_fr_view` 从 `gzis_t` 选 `.cpt`。

证据链：工作区经 `tt-dev` 合成的 `cqcr001`/`cqcr001_f01` 程序；2026-12-27 对该案例的实际修改。**这些名称/值只证明“按此模板可以做什么”，不是通用规则。**

### 2.3 关键反例：单据打印按钮不能自动使用查询画面的路由值

azzi988 保存后生成 `<交易程序>_rep.4gl` 的大致逻辑（见 §3）：

```text
LET ls_js = g_rep_wc,"<gzah003 值>"   # 如有
...
LET la_param.prog = "<报表入口作业>"
LET la_param.param[last] = ls_js      # 由 cl_cmdrun 传进 R 程序
```

- 对查询画面：`g_master.<路由字段>` 由用户选值 → CASE 有效。
- 对 azzi988 后台进入：**不经过查询画面**，不会自动给 `<路由字段>` 赋值；`ls_js` 是一段按格式拼的文本，`g_master.wc` 可能为空。若 R 入口无针对这种入口的解析/兼容分支，最终往往只走默认 `_f01`，甚至 `g_master.wc` 为空→`1=1` 全量打印。
- 另一个已支持该场景的参考入口，在 `g_master.wc` 为空时按逗号切 `ls_js`：第一段回填 `g_master.wc`，第二段作为 `<selector>`，再 `CASE` 选 `_fNN`。这至少说明：**要支持，需要入口代码显式解析和路由；不是 azzi988 配置本身自动完成。**
- 因此本技能必须要求：要么只承诺查询画面路由，要么实现并实测 T 类入口兼容；不能用“查询画面可选两个值”证明“单据打印也可选两个模板”。

**2026-12-27 10:52 现场只读复核**：
- `gzah_t` 当前已有 `aqct300_wf → cqcr001` 一行：`gzah006=aqct300_wf`、`gzah002=cqcr001` 正确落库；但 **`gzah003='1'`**、`gzah007='Y'`。
- 生成的 `com/inc/erp/aqc/aqct300_wf_rep.4gl` 已出现 `LET ls_js = g_rep_wc,",1"`。
- `erp/cqc/4gl/cqcr001.4gl` 无解析第二个值/`g_choose` 的 T 类兼容（`g_choose` 0 次、无按逗号拆 `ls_js`）；只有 `frtype` 默认和 CASE。
- 结论：`gzah003` 的 `1` 被错误当成“打印类型/模板号”填入。它实际是被追加到 where 文本后面的参数，不是路由字段。应先清空 `gzah003` 重存，核对 include；若要单据打印也选模板还得实现 T 类分支。最近临时表多批均为 9 行（全量），**不能**用它们证明单号筛选或多模板打印已通过。

## 3. azzi988：单据打印挂接

`gzah_t`（PK `gzah001+gzah005`）关键字段与规则（`erp/azz/4gl/azzi988.4gl` / `com/sub/4gl/s_azzi988.4gl` / `com/lib/4gl/cl_exe_rep.4gl`）：

| 字段 | 含义与校验 |
|---|---|
| `gzah001` | 交易程序（`gzza_t` 中 `gzza002='T'`、状态有效）；`azzi988.4gl:3124–3146` |
| `gzah005` | 序号，MAX+1；选择窗回传值也是生成 CASE 的 key |
| `gzah006` | **交易作业**：`gzzz_t.gzzz001=gzah006 AND gzzz002=gzah001 AND 状态Y`；误填报表作业常报 `azz-00697`（`:3818–3831`） |
| `gzah002` | **R 报表入口作业**：`gzzz_t` 中启用；不存在/未启用常报 `azz-00698`（`:3862–3872`） |
| `gzah003` | 报表元件参数：直接拼到 `g_rep_wc` 后（`LET ls_js = g_rep_wc,"<值>"`），是 where 条件文字的一部分，**不是模板类型/SCC/模板号**。默认留空 |
| `gzah008` | 报表作业的额外入参（逗号/引号格式），只有 R 程序自己读才生效；通常留空 |
| `gzah007` | 默认样板：选择 R 报表作业的列表按它排前/初选；不跳过选择窗，也不是 FineReport 默认模板。多条有效报表时才有作用 |
| `gzah004/gzahstus` | 客制/状态；有效需状态 Y |

- 保存后 `azzi988` 调 `s_azzi988_gen_include_4gl(交易程序)`：按交易程序所属模块写 `$COM/inc/erp/<模块>/<交易程序>_rep.4gl`，再在该模块 `4gl` 下 `r.c <交易程序>`（`azzi988.4gl:4510–4513`；`s_azzi988.4gl:81–225`）。**保存函数的 r.c 结果未严格判断，数据库有行不等于编译成功**，需查 include/编译。
- 有效配置=1：生成代码直接用 `la_param.prog`，不弹窗；>1：`cl_exe_rep()` 弹选择窗，按 `gzah006/作业范围` 与 `gzahstus='Y'` 查询，按 `gzah007 DESC,gzah005` 排序并初选第一行（`cl_exe_rep.4gl:107–228,242–364`）。
- 打印/快速打印都 include 同一 `_rep.4gl`，差别是 actionid `output`/`quickprint`；后者可能走直接送印设置，但不是换报表，也不绕过前面选择窗。
- 报表作业开窗按当前交易程序的模块筛 R 类；跨模块控件可能看不到目标，但手工输入校验只查作业启用（这不是建议跨模块配置，仅解释现象）。

## 4. FineReport 数据与登记

详见同目录 [README.md](README.md) 的 §2.3–2.5、§4.4–4.6，以及本次新增的 [adzp188 规格底表与批量补数](adzp188-bulk-spec.md)。关键点：

- 临时表前两列固定 `FR_SESSIONID VARCHAR2(255)` / `FR_TIMESTAMP TIMESTAMP(0)`，其余列按 adzp188 字段顺序；生成链的 `adzp151` 负责检查/创建/在结构变化时 DROP+CREATE；运行程序 `_chk_reptable` 只校验，不建表。
- `_fNN` 生成的 SQL 默认 `g_from` 是逗号 JOIN 的初稿，`g_where` 只有 `tm.wc`；真实业务 SQL 需要在 `sel_prep.sql.before` 覆盖。这里在默认 g_select/g_from/g_where 都已赋值后、filter/mask 与 `g_sql_ins` 前，才是稳定覆盖点。
- **CPT 自动样板**先从 `dzgh_t` 生成列。没在 adzp188 配排版时 `dzgh_t` 为空 → 自动数据集 `SELECT FROM <临时表> WHERE …` 没有列 → Oracle `ORA-00936`。自动样板覆盖已有 CPT 前只留一层 `.bak`，不能当保存键。
- **报错 `ERROR:There is no data!` 的旧说法需限定**：`cl_fr_view` 中 247–266 行有条件地调用 `cl_fr_data_rowcnt()`；其前置查询使用 `g_template`。普通 f01 调用通常不设 `g_template`，所以仅凭 `gzis011=1` 不能断定该预检会触发。无数据先核实临时表当前会话行/WHERE，再查模板参数。
- **`_fNN` 的 gzis_t 常由 adzp188 自动建**：`adzp188_draft_save` 在 `comp_save` 且无默认登记时可插 `gzis_t`（`adzp188.4gl:8445–8508`），默认 `gzis001=002=元件`、`default/default`、`gzis011=1`、`gzis012=N`、状态 Y。先查别重复造。`azzi360` 新增路径的校验要求 `gzzz_t` 中存在 `gzzz002='azzp360'` 的作业，现场没有 `_fNN` 这样的作业；因此它**不能**被假定为 f01 模板登记的必经/可用入口。这是源码+只读数据推断，未实点该界面。
- 数据集合取 `fr_sessionid`、`fr_timestamp` 两个参数；SQL 用 `TO_CHAR(fr_timestamp,'YYYY-MM-DD HH24:MI:SS')` 比较。FineReport 数据集字段名等于 SQL 返回列名，所以中文别名可读但改别名要同步全部模板绑定；默认推荐原名。
- FineReport 的完整 URL/验证码链路在本地 `cl_fr.4gl` 有缺失函数（`cl_fr_chk_set_url` 等），本文不推断细节；以现场可观察的 viewlet/数据结果为准。

## 5. 验收顺序

1. **对象/素材**：`gzza_t/gzzz_t` 的 R 程序/作业/状态；`gzde_t` 的 `_fNN` FR 类型（`gzde006=3` 等）；签出成功。
2. **规格/生成**：`dzga/dzgi/dzgc/dzgd/dzgj` 条数、序号、归属键；用户 `保存底稿→生成报表元件(4gl)`；`ALL_TAB_COLUMNS` 与生成 `g_sql` 一致（包含固定两列）。
3. **代码/编译**：`tt dev` verify/apply/deliver；服务端 4gl/包确实更新；用户 F6/F7/设计器上传编译成功。`apply` 本身不编译。
4. **运行取数**：至少正常、另一条件（或空数据）各跑一次；查最新 `FR_SESSIONID/FR_TIMESTAMP`、行数、单号范围、明细粒度/空值等。全量行不能替代筛选正确证据。
5. **模板/登记**：`gzis_t` 有效候选、模板文件可加载；两个数据集参数返回本次同一会话数据。
6. **入口/打印**：查询画面默认及另一个 SCC 值分别到正确 `_fNN`；若挂 azzi988，以**单张单据**从打印/快速打印发起并核对只含该单。若要多个打印模板从单据按钮选择，需验证 T 类入口分支，不只验证查询画面。

## 6. 尚未实机验证 / 边界

- 本轮工作为源码/只读数据研究，没有实际在 T100 设计器点保存/生成，也没有实机点单据打印或 FineReport。凡“会/应”属于代码推演时已在技能中要求 Agent 实测。
- 现有现场证据：`cqcr001_f01` 可生成 20 列临时表（2 技术列+18 业务列）；`cqcr001` 新代码有 SCC 绑定、`frtype` 默认/CASE；用户已上传（截图显示下拉可用）。没有证据证明从 azzi988 按钮按单号/多模板实际跑过。
- 发现的具体现场风险：`gzah003='1'` 误填进 include；`cqcr001.4gl` 没有 T 类入口兼容；这些应作为待修项，不应写成技能模板。
- `azzi360` 对 f01 手工新增会被拦、以及 f01 自动 gzis 的假设来自源码和库数据，非页面实操；需要 UI 验收时由用户确认。
- 多语言/用户角色行在当前数据几乎都只有 default/default；用户/角色选模板分支源码存在但未实机验证。
- `cl_fr_chk_set_url`、`cl_fr_chk_gzgh013`、`cl_fr_chk_get_db_ip_port`、`cl_fr_chk_ac`、`cl_fr_chk_lic` 等实现缺失；URL 参数/验证码不细写。完整 CPT XML 以 FineReport 设计器导出为准。

## 7. 源码索引（本地镜像相对路径）

- `erp/azz/4gl/azzi900.4gl`：类别/模块自动带出、`gzza_t` 插入
- `erp/azz/4gl/azzi910.4gl`：程序存在校验、`gzzz_t`
- `erp/adz/4gl/adzp270.4gl`：复制条件/生成链
- `erp/azz/4gl/azzi901.4gl`：`_f` → FR 的 `gzde006=3`
- `erp/azz/4gl/azzi988.4gl`、`com/sub/4gl/s_azzi988.4gl`、`com/lib/4gl/cl_exe_rep.4gl`：单据打印挂接
- `erp/adz/4gl/adzp188.4gl`、`sadzp188_tab.4gl`、`sadzp188_gencpt.4gl`、`adzp151.4gl`：规格/生成/临时表/自动 CPT
- `erp/azz/4gl/azzi360.4gl`：模板维护及校验
- `com/lib/4gl/cl_fr.4gl`：模板选择/临时表检查/会话键
- 样例工作区：`cqcr001` / `cqcr001_f01` 的 `.4gl/.tap/.tgl`；`cisr001_f01` 的 evidence 在 `fr/evidence/`
