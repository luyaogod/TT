# 画面设计器（tzs）与蓝图 —— 用户做画面，agent 只给建议

> 本文回答一件事：**用户在设计器里设计 tzs 画面时，agent 能给出什么有用的建议**（表关系、容器、表格、字段、控件、开窗/校验/下拉的用法），以及"我们的开发目标现在素材够不够"。
> 证据来源：`../codegen/`（设计→生成流水线，`ARCHITECTURE.md`）、`../designer-src/`（设计器反编译源码，只读）、仓库自带的三份真实 `.tzs` 夹具（`testdata/tzs-mini/`）、`engine/src/Designer/Fns/`（tzs 引擎的动词与规格模型）。
> 上游素材见 [01–07](README.md)；本文只讲**画面这一层**怎么决策、要用户先备什么、agent 评估到什么程度。
> 维护提示：技能只随产品分发、读不到本目录，所以**给 agent 用的要点已内联**在 `skills/tt-dev-flow/SKILL.md` 的 §2.4 / §5.7；本文是展开与证据，改规则时两处一起改。

## 1. 一句话结论

`.tzs` 是 T100 的**设计包**（zip：`.tsd` 规格 + `.4fd` 画面 + `.bdx` + `ver`）。它同时决定两件事：**用户看到什么**、**生成器生成什么**——判型（骨架模板）、表关联（CRUD/JOIN/页签归属）、字段身份与控件（进不进 DML、怎么录入）全在画面里定，再编译成 `.42f`/`.42s`、上传进 `dz*` 规格库、重产 `.tab`→`.tgl`→`.4gl`。

所以画面**是素材的消费方，也是素材是否足够的最终检验点**。但它本身是重活（布局、控件、事件都靠设计器交互），**正常由用户自己做**；agent 的职责是动手前把画面决策讲清楚、把要预建的素材列出来，而不是替用户画。

## 2. 包结构与产物

| 文件 | 是什么 | 谁写 |
|---|---|---|
| `<prog>.tsd` | **规格**：字段（含开窗/校验/SCC/必填/可读写）、表关联、参考字段、串查程序、树、动作、多语言、加点 CDATA | 设计器（引擎 `save` 渲染） |
| `<prog>.4fd` | **画面**：容器树 + 控件（`widget`/`fieldType`/`noEntry`/`required`/坐标） | 设计器 |
| `<prog>.bdx` | 设计器内部索引 | 设计器 |
| `ver` | 包版次（签出/下载通道写入，`adzp110`） | `r.*` 工具链 |
| 编译产物 | `.42f`（画面，`r.f`/`gen42f`）+ `.42s`（多语言字符串表，`r.g42s`） | `r.f` / `r.g42s` |
| 生成产物 | `.tab`（蓝图）→ `.tgl`（骨架）→ `.4gl`（程序） | `sadzp030_tab*` + `adzp150` |

- `tt dev open` 会把服务器上的 `.tsd`/`.4fd` 一并拉进工作区 `materials/`（服务器没给的记进 `missing[]`），所以**评估画面不必开设计器**（见 §8）；`.tzs` 表单包本身也以 `.tsd`+`.4fd` 为必需条目（`internal/dev/pkgfile`）。
- `.4fd` 的字段有 `fieldType` 三态，这就是 §6 末尾说的"字段身份"：`TABLE_COLUMN`（实栏位）/ `COLUMN_LIKE`（借类型）/ `NON_DATABASE`（纯画面）。

## 3. 画面影响代码生成的三条杠杆

| 杠杆 | 画面上的决定 | 生成侧后果 | 证据 |
|---|---|---|---|
| **① 画面型态（判型）** | 有没有查询表格区 `s_browse`、它是 `Table` 还是 `Tree`；有没有单身/几张表 | 判型 → 骨架模板（`i01`/`t01`/`i13`/`i05`/`i04`…），模板不同则程序结构、页签、数组都不同 | `sadzp030_tab_relation.4gl:830-956`；`has_browse()` 读 `dzfs010` |
| **② 表关联** | 哪张表是主表（`main`）、放单头（`head`）、父表（`parent`）、`pk`/`fk_*`/`upper_*`/`this_key`、明细行三开关 | `.tab` 蓝图：单头 RECORD、明细 DYNAMIC ARRAY、键数组、JOIN、页组、页签归属、能否页签内新增 | `sadzp030_tab*.4gl`；`ARCHITECTURE.md` §7 |
| **③ 字段身份与控件** | 控件代号带不带表名、`widget` 控件族、`req`/`can_edit`/`can_query` | 带表名 → 进 SELECT/INSERT/UPDATE/查重；借类型 → 只改名；纯画面 → 无 SQL | `ARCHITECTURE.md` §7.4；`sadzp030_tab.4gl:2508-2539`（范围检核） |

判型速查（`sadzp030_tab_relation.4gl`）：

| 画面特征 | 型态 | 说明 |
|---|---|---|
| 有 `s_browse`=Table + 无单身 | `i01` | 单档 + 查询表格（最常见的基础资料维护） |
| 有 `s_browse`=Table + 有单身 | `t01`（或假双档 `i07`） | 单头 + 明细；`dzag004` 全空时判假双档 |
| 无 `s_browse` + 有单身 | `i09`（或 `i12`） | 没有查询表格区 |
| `s_browse`=Tree | `i05` / `i13` / `i04` / `i08` | 树状单档 / 六阶树 / 树状主从 / 树状单档+单身 |
| 没有单头（`main` 表为空） | `i02` / `t02` | 单档多栏 / 双档多栏（多栏布局） |
| WS / 元件 / 报表 | `m00` / `p00` / `r01` | 不走画面骨架 |

> 这一层是**用户的第一决策**：要不要查询表格区、要不要树、几张表、谁放单头。定错了后面代码结构基本要重来。

## 4. 画面结构的词汇

| 容器 | 用途 | 备注 |
|---|---|---|
| `Folder` + `Page` | 页签组 / 每页 | 页签顺序、`page_id` 由规格决定 |
| `Group` | 区块（带标题边框） | 单头区常用它分栏 |
| `Grid` | 栅格（自由布局） | 最常用；`posX/posY/gridWidth/gridHeight` |
| `HBox` / `VBox` | 横向 / 纵向排列 | 只做布局 |
| `Table` | **表格**（多笔显示；`s_browse`/`s_detailN` 默认用它） | 要绑表（见下） |
| `ScrollGrid` | 可卷动表格（重复区块） | 多笔输入/明细 |
| `Tree` | 树（`s_browse` 做成树 → 判型走 `i13/i05/i04/i08`） | 需配 `tree` 规格（递归/六阶） |

**表关联段**（`.tsd`）：这是"连线"落到文件里的样子。

```xml
<table ver="1" cite_std="N">
  <tbl name="apca_t" main="Y" head="Y" pk="" fk_detail="" parent="" fk_master="" src="s"
       upper_table="" upper_key="" this_key="">
    <sr name="s_browse" src="s" insert="Y" delete="Y" append="Y" cascade="N" kind="Table"/>
  </tbl>
  <tbl name="apcb_t" main="N" head="N" parent="apca_t" ...>
    <sr name="s_detail1" src="s" insert="Y" delete="Y" append="Y" cascade="Y" kind="Table"/>
  </tbl>
</table>
```

| 属性 | 含义 | 生成侧 |
|---|---|---|
| `main` / `head` | 主表 / 放在单头区 | 判型与单头 RECORD |
| `parent` | 挂在谁下面（页阶层级、页签归属） | 第几层、索引、页签 |
| `pk` / `fk_detail` / `fk_master` | 主键、本表外键、对主档外键 | 键数组、JOIN `ON` |
| `upper_table` / `upper_key` / `this_key` | **三层二显**（属于哪一笔上层记录） | JOIN `AND`（`32wc`） |
| `<sr>` 的 `insert` / `delete` / `append` / `cascade` | 该明细能否在页签内**新增/删除/追加/连动** | `dzfs006..009` → `.tab` 的 `detail_ins/detail_del/detail_app/connect`（`sadzp030_tab_de.4gl:54-57`） |
| `<sr kind>` | 该区块的容器类型（Table/Tree/…） | `has_browse()` 读 `dzfs010` |

## 5. 表关系建议（最常返工的一处）

结论按 [`codegen/diagrams/fk-vs-upper.html`](../codegen/diagrams/fk-vs-upper.html)（设计器 `TBLControl.ParentTBL`/`TBLModifyBox` + 真实生成结果）：

1. **FK 回答"属于哪张单"，upper 回答"属于哪一笔单身"**；两者拼成同一句 JOIN 的前后半段（`fk_master[i]=fk_detail[i]` → `ON`；`upper_key[i]=this_key[i]` → `AND`）。
2. **`upper_key` 与 `this_key` 数量必须相等、按位置配对**；设计器会报「FKMaster 與 FkDetail 設定數量不同」。
3. **两种等价写法，别各写一半**：
   - A（推荐）：FK 直接指到单身（`fk_master` 含 `seq`），`upper_*` 留空；
   - B：FK 只到主档，`upper_table`+`upper_key`+`this_key` 补 `seq`；
   - C（翻车）：只填 `this_key` 不填 `upper_*` → 生成 `AND  = xmdducseq` 这种**空列**，SQL 跑不动。
4. **判据只有一句**：子表的 `seq` 是不是"单身项次"。是 → 放进 FK 或 upper（二选一）；不是（本表流水）→ upper 留空，填了反而多出错误条件。
5. 生成器不会再重复写 `ent/docno`（三层二显有"减法"，`sadzp030_tab.4gl:3466`）——所以看到 JOIN 里只剩 `AND xmdcseq = xmddseq` 是**对的**，不是漏填。
6. FK 的来源是 **r.t 的表定义**（`<fk fk_table/fk_detail/fk_master>`），设计器连线只是把它带出来；**表里没定义 FK，画面上连线永远是空的** → 这是 r.t 与画面之间的硬依赖。

## 6. 字段建议：控件"四件套"

画面上一个字段的可用配置，在 `.tsd` 里就是这些属性：

| 属性 | 含义 | 值从哪来 | 生成侧 |
|---|---|---|---|
| `widget` | 控件族 | r.t 栏位属性的"控件"（`dzej_t` 的 `GENERO_WIDGETS`） | 值域与录入方式 |
| `i_zoom` / `c_zoom` | 编辑时开窗（标准 / 客制） | **r.q 的编号** | 按钮开窗、回传 `g_qryparam.returnN` |
| `chk_ref` | 校验带值设定 | **r.v 的编号** | 运行时 `cl_chk_validate` 检查/带值 |
| `items` | 下拉值域 | **SCC 分类码**（如 `8502`） | `.tab def_scc` → 运行时取 SCC |
| `req` / `can_edit` / `can_query` | 必填 / 可改 / 可当查询条件 | `req` 来自 r.t（`dzep005`）；可改/可查询是规格层开关 | 检核；`required`/`noEntry` 由 `formcheck` 比对 |
| `default` / `max,min` / `max_compare,min_compare` | 默认值 / 范围 | 同上（r.t 栏位属性） | `<check id="range">` + `cl_ap_chk_range` |

> 数据类型/长度/小数位不在画面上重复定义，来自表定义（`.4fd` 的 `RecordField` 带 `sqlType`/`precision`/`length`）；画面只管"用哪个控件、能不能改、要不要开窗/校验"。

**关键机制（少返工的诀窍）**：这些值在 **r.t 的栏位属性**（`dzep_t`）里就有，r.t 产出 `.tbl` 的 `<col_attr>`；设计器**拖字段到画面时整组带出**（`designer-src/.../AddComponetsUndoRedoCommand.cs:133-138`、`SpecFieldNode.cs:378-397`），画面只是覆盖它。所以"画面要什么"最好在 r.t 就配好：

| r.t 栏位属性 | `.tbl col_attr` | 画面 `field` |
|---|---|---|
| `dzep010`（经 `dzej_t`） | `widget` | `widget` |
| `dzep011` | `items` | `items`（SCC） |
| `dzep012` | `default` | `default` |
| `dzep013/025`、`dzep014/026` | `max_compare/max`、`min_compare/min` | 范围检核 |
| `dzep017/018` | `i_zoom` / `c_zoom` | 开窗 |
| `dzep019` | `chk_ref` | 校验带值 |
| `dzep020/021/023` | `prog_rel` / `format` / `case` | 串查 / 格式 / 大小写 |

控件选择（官方中文名取自 `designer-src/.../langs/zh-cn.xaml`）：

| 场景 | 控件 | 配套素材 |
|---|---|---|
| 自由文本（单行 / 多行） | `Edit` / `TextEdit` | — |
| 要按开窗选值 | `ButtonEdit`（编辑开窗） | **r.q**（`q_`/`cq_`）；回传字段列清楚 |
| 固定枚举下拉 | `ComboBox`（下拉选单） | **SCC**（`items`=分类码）；少量本程序专用可用本地选项 |
| 是/否、多选 | `CheckBox` | 常量 `Y`/`N` |
| 日期 / 日期时间 | `DateEdit` / `DateTimeEdit` | — |
| 少数几选一（横排） | `RadioGroup` | 本地选项或 SCC |
| 只读显示（带出说明） | `FFLabel` / 参考字段 | **r.t 的 `ref_field`**（参考表/键/回传） |
| 双击调别的作业 | 串查字段 | **`<pfield>`**（串查程序，`prog_rel`） |
| 多语言文本 | 多语言字段 | 多语言表（r.t 类型 `L`） |

三种字段身份（`ARCHITECTURE.md` §7.4）：**实栏位**（代号带表名，进 DML）、**借类型**（`l_xxx` 但有 table/column，只改名）、**纯画面**（无 SQL）。把纯画面字段写进 SELECT、或把实栏位当临时变量用，都会在生成/编译期出问题。

## 7. 素材联动矩阵：画面想要什么 → 用户先建什么

| 画面上的东西 | 用户要先建的素材 | 没做的症状 |
|---|---|---|
| 单头/明细表、字段、FK | **r.t**（adzi140）建表/加字段/加 FK 并「执行异动」 | 字段拖不进、连线无 FK、代码 `LIKE` 编译失败 |
| 字段有开窗按钮 | **r.q**（adzi210）`q_xxx`/`cq_xxx` | 按了报找不到程序；或只能手写 `q_common` |
| 字段输入即校验/带值 | **r.v**（adzi220）`v_xxx` + 失败文案的**消息码** | 生成器 `adz-01116/01117` 自动降级成"检查存在" |
| 下拉的固定枚举 | **SCC**（azzi600）分类码 + 值 + 说明 | 下拉空白（不报错，最难查） |
| 可维护的小型基础资料 | **ACC**（azzi650）+ azzi910 注册 | `sub-00294/00295`；只能写专用程序 |
| 只读带出说明（参考栏位） | r.t 的 `ref_field`（参考表/参考键/回传字段） | 参考栏位建不起来（必须放在 Table/Tree 里） |
| 自定义按钮/动作 | 画面 `act` 规格 + 代码里的 action 加点 | 按钮点了没反应/没有生成槽位 |

> 顺序仍是：[06 §3](06-素材依赖与开发流程.md) 的表 → 消息码 → SCC → r.q/r.v → ACC，**最后才是画面**（因为画面要把上面这些东西挂上去）。反过来做（先画画面再补素材）会在生成阶段返工。

## 8. agent 怎么评估（只读四招 + 边界）

| 想知道的 | 做法 |
|---|---|
| 这支程序现在长什么样（判型/页签/字段） | `tt dev open <程序> --form` → 读 `materials/*.tsd`/`*.4fd`/`*.tab`；`tt dev brief` 给判型、页序、`page_id` |
| 用户给的 `.tzs` 里有什么 | `tt dev tzs export <包.tzs> -o <目录>`（纯解压，只读参考）→ 读 `.tsd` 的 `<table>`/`<field>`/`<hfield>`/`<rfield>` |
| 画面与编译结果是否一致 | `tt dev tzs formcheck --form42f <表单.42f> --tzs <包.tzs>`：四组差异（存在性/编号/可写性/控件族），退出码 6=有确定差异 |
| 素材建了没有 | `tt dict r.t <表>`、`tt dict r.q --kw`、`tt dict r.v --kw`、`tt dict scc <码>`、`tt dict msg`、`tt dict acc show` |

**边界**（写进技能里）：

- agent **不替用户改 `.tzs`**：画面是设计器交互活，`tt dev tzs` 的 55 个动词要引擎 + 工作区，多数环境不具备；即使具备，本技能的定位也只是**给建议**。
- agent **不执行 DDL**（`tt db sql` 只读）；表/字段/FK 的变更只能列清单让用户在 r.t 做。
- **不要假设每支程序都有表关联段**：单档/纯查询/报表类可能 `<table/>` 为空（实测 `aapp320` 是空段 + 全 `COLUMN_LIKE`/`NON_DATABASE`），这类程序的画面字段身份以 `.4fd` 的 `fieldType` 为准。
- `export` 的产物是**只读参考**，改完不要手工塞回包（`tt dev tzs` 的红线）。

## 9. 常见坑

| 坑 | 症状 | 怎么办 |
|---|---|---|
| 层级/型态定错（该 `t01` 做成 `i01`） | 代码没有明细数组/页签，改起来等于重写 | 先定"几张表、谁在单头、要不要树"，再动手 |
| `upper_key`/`this_key` 半填 | JOIN 出现 `AND  = xxx`（空列），SQL 跑不动 | 两条路选一条（§5.3）；数量与位置对齐 |
| 把纯画面字段当实栏位 | 生成器不生成该栏位的 DML，运行期取不到值 | 确认 `fieldType`（`TABLE_COLUMN` vs `NON_DATABASE`） |
| 控件族与素材不匹配（`Edit` 却配了开窗码） | 画面没有开窗按钮；`formcheck` 报控件族差异 | 开窗一律 `ButtonEdit`；下拉一律 `ComboBox` |
| 明细行操作开关没配 | 页签内不能新增/删除，或不该连动却连动 | 按业务定 `insert/delete/append/cascade` |
| 页签层级过深 | 生成数组/索引层数多、维护困难 | 常规 3 层（主档→单身→子表），4 层要慎重（`codegen/diagrams/case-aqct300-4levels.html`） |
| 改了画面没重产 | `.42f`/`.4gl` 还是旧的，行为不一致 | 上传规格后重产（`r.c3`/`r.f`/`r.c`/`r.l`），再做 `formcheck` |
| 画面与代码同时改 | 重产覆盖/版次冲突、加点错位 | 一边改完再另一边；重产前先 `tt dev status` 看工作区状态 |

## 10. 没做的事（后续可验证）

- 没在真设计器里逐项操作验证"拖字段带出 `col_attr`"的完整链路（证据是反编译源码 + `.tbl`/`.tsd` 实测数据），控件覆盖顺序（画面 vs r.t）未逐一实测。
- `dzfs010` 之外的容器类型（ScrollGrid/Group）是否也参与判型，只确认了 `Table`/`Tree`/空三种分支。
- 树状型态（`i04/i05/i08/i13`）的 `tree` 规格细节（`dzff_t` 的六阶配置）未展开，需要时看 `sadzp030_tab_relation.4gl` 的 `is_i13/is_i04`。
