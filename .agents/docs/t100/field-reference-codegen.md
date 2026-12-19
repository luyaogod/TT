# T100 设计器「字段参考设定」对代码生成的影响

> 调研范围：仓库当前快照中的设计器源码与 `codegen` 资料。
> 范围只讨论 `.tsd` 的 `<ref_field>/<rfield>`（字段参考 / 参考说明带值），不包括开窗 `r.q`、校验带值 `r.v`、多语言字段 `<multi_lang>` 或串查 `<pfield>`。

## 一句话结论

这组设定描述的是一条**只读说明字段的关联查询**：源控件是输入键，`_desc` 控件接收另一张表的结果列。设计器把设定写进 `.tsd`，上传后落入 `dzai_t`；蓝图生成器据此生成三样东西：记录定义的类型、源字段输入后的 `ap_ref_array2` 查询块、以及列表/资料载入 SQL 中的 `LEFT JOIN`。它**不是开窗选择，也不是存在性校验**；键不存在时不会替程序报错止损。

## 七个栏位的真实含义

你列出的 UI 文案与仓库中这份设计器快照不完全同字。快照里的分组叫「字段参考设定」，属性名和 `codegen` 的 `dzai_t` 列一一对应如下（以 XML 属性名为准）：

| 你列出的栏位 | 快照 UI 文案 | `.tsd` 的 `<rfield>` 属性 | 示例 | 生成器用它做什么 |
|---|---|---|---|---|
| 控件名称 | 控件名称 | `name` | `xmdc006_desc` | 定位接收说明的 `_desc` 控件；生成赋值目标 |
| 依附控件名称 | 依附控件名称 | `depend_field` | `xmdc_t.xmdc006` | 源键控件；单键运行时查询直接取它的值 |
| 依附关联字段 | 对应传值设定 | `correspon_key` | `xmdc006` 或 `xmdcsite,xmdc028,xmdc029` | 查询条件**左侧**：源字段列表，或夹在其中的单引号常量 |
| 参考表格编号 | 数据参考表格 | `ref_table` | `oocal_t` | 被查询的实体表，进入 `FROM` / `LEFT JOIN` |
| 参考关联字段 | 数据参考外键 | `ref_fk` | `oocal001` 或 `inabsite,inab001,inab002` | 查询条件**右侧**：被参考表的键字段列表，与左侧按位置配对 |
| 参考语系字段 | 数据参考语系 | `ref_dlang` | `oocal002` | 有值时追加语系条件；可为空 |
| 参考结果字段 | 数据参考回传 | `ref_rtn` | `oocal003` | 被 `SELECT` 并塞回 `_desc` 的那个字段，通常是名称/说明列 |

这七个属性在 [SpecReferenceNode.cs:32-118](<D:/我的项目/TT/.agents/docs/t100/designer-src/SpecDesignerCommon/ViewModel/SpecReferenceNode.cs#L32-L118>) 中定义，新建节点时全部写出见 [SpecReferenceNode.cs:349-366](<D:/我的项目/TT/.agents/docs/t100/designer-src/SpecDesignerCommon/ViewModel/SpecReferenceNode.cs#L349-L366>)。上传时原样写入 `dzai005/007/008/009/010/011` 等列，见 [sadzp060_1.4gl:2087-2092](<D:/我的项目/TT/.agents/docs/t100/codegen/01-server/orchestration/sadzp060_1.4gl#L2087-L2092>)。

## 设计器侧已经做了哪些事

1. **目标必须是 `_desc` 控件。** 选中不是 `_desc` 结尾的控件会提示「参考栏位的控件名称结尾若不是 `_desc`，则参考栏位的设定无作用」，见 [SpecPropertyEditor.xaml.cs:767-789](<D:/我的项目/TT/.agents/docs/t100/designer-src/SpecDesigner.SpecEditor/SpecPropertyEditor.xaml.cs#L767-L789>)。蓝图也确实只是拿源字段名拼 `_desc` 去找控件，见 [sadzp030_tab.4gl:2913-2919](<D:/我的项目/TT/.agents/docs/t100/codegen/01-server/blueprint/sadzp030_tab.4gl#L2913-L2919>)。它不是强制禁止，而是名字不符就没有对应代码。
2. **选依附控件可从 r.t 的习惯设定自动带入。** 当 `depend_field` 是 `表.字段` 两段式时，设计器在本地 `tables.xml`/`<表>.tbl` 的 `<ref_field>` 中找 `depend_field` 相同的预设，并复制 `correspon_key/ref_table/ref_fk/ref_dlang/ref_rtn`；同时把目标改名为 `<字段>_desc`（重名会另取唯一名），见 [SpecReferenceNode.cs:202-260](<D:/我的项目/TT/.agents/docs/t100/designer-src/SpecDesignerCommon/ViewModel/SpecReferenceNode.cs#L202-L260>)、[TableColumnHelper.cs:255-265](<D:/我的项目/TT/.agents/docs/t100/designer-src/SpecDesignerCommon/Helpers/TableColumnHelper.cs#L255-L265>)。这是 r.t 栏位属性里配好的参考关系被拖到画面的入口。
3. **换参考表会清空三项。** 改 `ref_table` 时 `ref_fk/ref_dlang/ref_rtn` 被清空，见 [SpecReferenceNode.cs:218-223](<D:/我的项目/TT/.agents/docs/t100/designer-src/SpecDesignerCommon/ViewModel/SpecReferenceNode.cs#L218-L223>)。所以应先定参考表，再填右侧键、语系、结果。
4. **必填但不查语义。** `name/depend_field/correspon_key/ref_table/ref_fk/ref_rtn` 非空才通过设计器属性校验，`ref_dlang` 可为空，见 [SpecReferenceNode.cs:293-345](<D:/我的项目/TT/.agents/docs/t100/designer-src/SpecDesignerCommon/ViewModel/SpecReferenceNode.cs#L293-L345>)。它不校验列是否属于该表、键是否成对、是否唯一。
5. **影响接收控件在 `.4fd` 中的元数据。** `ref_table/ref_rtn` 会写入该控件的 `sqlTabName/colName` 并重算 `fieldType`；`ref_rtn` 还用于生成默认标题/注释，见 [SpecAttributeUndoRedoCommand.cs:151-168](<D:/我的项目/TT/.agents/docs/t100/designer-src/SpecDesignerCommon/UndoRedo/SpecAttributeUndoRedoCommand.cs#L151-L168>)、[SpecNodeTransform.cs:164-188](<D:/我的项目/TT/.agents/docs/t100/designer-src/SpecDesignerCommon/ViewModel/SpecNodeTransform.cs#L164-L188>)。语料中它可以是 `FFLabel`，也可以是只读 `Edit`，通常 `style="reference"`；目标仍只是画面显示列，不是要保存的业务栏位。

## 七项如何变成生成的 SQL 和 4GL

### 1. 蓝图先决定「为谁生成」

主档/单身循环到源字段 `X` 时，只有检查到同一套规格里存在 `X_desc`，才创建 `<reference>` 节点；随后按目标名、版次、使用标示从 `dzai_t` 取回七项值，见 [sadzp030_tab.4gl:2585-2645](<D:/我的项目/TT/.agents/docs/t100/codegen/01-server/blueprint/sadzp030_tab.4gl#L2585-L2645>)。浏览区则扫描列名里带 `_desc` 的列生成 `<bs_reference>`，见 [sadzp030_tab.4gl:1347-1568](<D:/我的项目/TT/.agents/docs/t100/codegen/01-server/blueprint/sadzp030_tab.4gl#L1347-L1568>)。

单键和多键的取值方式不同：

- 单键：生成节点 `ref_field = depend_field`，`map_field = correspon_key`，见 [sadzp030_tab.4gl:2681-2700](<D:/我的项目/TT/.agents/docs/t100/codegen/01-server/blueprint/sadzp030_tab.4gl#L2681-L2700>)。
- 多键：从 `correspon_key` 里剥出带单引号的固定值，其他源字段按顺序与 `ref_fk` 剩下的列配对；见 [sadzp030_tab.4gl:2652-2690](<D:/我的项目/TT/.agents/docs/t100/codegen/01-server/blueprint/sadzp030_tab.4gl#L2652-L2690>)、[sadzp030_tab.4gl:2813-2909](<D:/我的项目/TT/.agents/docs/t100/codegen/01-server/blueprint/sadzp030_tab.4gl#L2813-L2909>)。固定值必须带单引号，不能带双引号；否则不会按常量切分或会触发 `adz-01118`。

### 2. WHERE 条件不是完全照抄配置

- **`ent` 会先去重、再自动补。** 生成器先从 `correspon_key` 和 `ref_fk` 两个列表里删掉 `*ent` 项，再看 `ref_table` 是否含 `ent` 列，有则加 `ent = g_enterprise`；见 [sadzp030_tab_relation.4gl:629-653](<D:/我的项目/TT/.agents/docs/t100/codegen/01-server/blueprint/sadzp030_tab_relation.4gl#L629-L653>)、[sadzp030_tab.4gl:2703-2709](<D:/我的项目/TT/.agents/docs/t100/codegen/01-server/blueprint/sadzp030_tab.4gl#L2703-L2709>)、[sadzp030_tab.4gl:3958-4023](<D:/我的项目/TT/.agents/docs/t100/codegen/01-server/blueprint/sadzp030_tab.4gl#L3958-L4023>)。标准 r.t 预设里两列都带 `ent` 是正常的，不要自己把它改写成 `g_enterprise`。调用端只把排在最前的自动条件改写成 `ent = g_enterprise`，不要依赖它自动补 `site`；多据点键要显式写出来。
- **`ref_dlang` 是列名，不是变量名。** 有值时生成 `AND <ref_dlang> = <语系变量>`；字段名前两码为 `gz` 或 `dz` 的走 `g_lang`，其余走 `g_dlang`。见 [sadzp030_tab.4gl:2672-2679](<D:/我的项目/TT/.agents/docs/t100/codegen/01-server/blueprint/sadzp030_tab.4gl#L2672-L2679>)、[sadzp030_tab.4gl:1523-1529](<D:/我的项目/TT/.agents/docs/t100/codegen/01-server/blueprint/sadzp030_tab.4gl#L1523-L1529>)。留空就是完全不产生语系条件；单语/无需语系的表应当留空，多语表漏填则可能取到不定语系或产生多行。
- **`ref_fk` 里剩下几列，就要求几个值。** 单键是 `<ref_fk>=?`；多键为 `f1=? AND f2=?`，最终组装成 `SELECT <ref_rtn> FROM <ref_table> WHERE ...`。被参考表没有的列不要写；不要写 `=`、`AND`、`?`、`WHERE` 或整段 SQL 到这些栏位。

### 3. 输入时的动态带值

`<reference>` 经 [adzp150.4gl:3358-3364](<D:/我的项目/TT/.agents/docs/t100/codegen/01-server/generator/adzp150.4gl#L3358-L3364>) 分派到 [sadzp150_object.4gl:280-399](<D:/我的项目/TT/.agents/docs/t100/codegen/01-server/generator/sadzp150_object.4gl#L280-L399>)，输出形如：

```4gl
INITIALIZE g_ref_fields TO NULL
LET g_ref_fields[1] = <源控件变量>
CALL ap_ref_array2(g_ref_fields, "SELECT <ref_rtn> FROM <ref_table> WHERE ...", "")
     RETURNING g_rtn_fields
LET <name变量> = '', g_rtn_fields[1], ''
DISPLAY BY NAME <name变量>
```

它被放到源字段的 `AFTER FIELD` 加值点（`input.a.<page>.<源字段>`），见 [sadzp150_fieldchk.4gl:632-641](<D:/我的项目/TT/.agents/docs/t100/codegen/01-server/generator/sadzp150_fieldchk.4gl#L632-L641>)。现场 `axmt500_wf.4gl` 在 `AFTER FIELD xmda058` 中对应的真实生成块可对照 [axmt500_wf.4gl:20238-20246](<D:/APPS/TT Desktop/mirror/福联-超融合-1区/erp/axm/4gl/axmt500_wf.4gl#L20238-L20246>)。因为它在加值点里，**若该点已经被手改过，只改字段参考设定重产未必会刷新旧的带值代码**；要实际核对生成结果。

### 4. 列表/资料载入时的 JOIN

同一份设定还被 [sadzp150_object.4gl:1198-1434](<D:/我的项目/TT/.agents/docs/t100/codegen/01-server/generator/sadzp150_object.4gl#L1198-L1434>) 拿去做 SQL 拼接：从生成的 `ref_sql` 中截出表、结果列和 WHERE，把占位符按 `correspon_key` 换成源表列，再追加 `LEFT JOIN <ref_table> tN ON ...` 并选择 `tN.<ref_rtn>`。因此主档刷新、单身 `b_fill` 和 browse 不需要逐笔再开游标，载入时就把说明带回来；现场代码可在 `axmt500_wf.4gl` 看到多条按同一规则生成的 join，例如 [axmt500_wf.4gl:43913-43931](<D:/APPS/TT Desktop/mirror/福联-超融合-1区/erp/axm/4gl/axmt500_wf.4gl#L43913-L43931>)。每多一个接收 `_desc`，一般就多一列选取、通常多一个 JOIN 别名，不会自动与别的 `_desc` 合并。

另外，对没有底表栏位的 `FFLabel`，蓝图会用 `ref_table.ref_rtn` 推断画面变量类型；生成后的 `DEFINE ... xxxx_desc LIKE 目标表.结果列` 即由此而来，见 [sadzp030_tab_ma.4gl:396-444](<D:/我的项目/TT/.agents/docs/t100/codegen/01-server/blueprint/sadzp030_tab_ma.4gl#L396-L444>)。`DML` 只写实栏位，不写这类说明列。

### 5. 配置不全时是「静默不生成」

若最后取出的结果列、参考表或 WHERE 任一项为空，蓝图直接把刚建的 `<reference>` 节点删掉，见 [sadzp030_tab.4gl:2717-2723](<D:/我的项目/TT/.agents/docs/t100/codegen/01-server/blueprint/sadzp030_tab.4gl#L2717-L2723>)、[sadzp030_tab.4gl:1551-1556](<D:/我的项目/TT/.agents/docs/t100/codegen/01-server/blueprint/sadzp030_tab.4gl#L1551-L1556>)。所以「保存没有红字/重产也没编译错，只是说明一直空白」时，先核对七项和目标控件是否齐全，而不是先猜数据库没数据。

## 正确使用的步骤

1. 在画面放源键控件（如 `xmdc006`）和一个显示控件，显示控件的字段代号命名成 `源键名_desc`（如 `xmdc006_desc`；浏览区通常是 `b_xmdc006_desc`）。样式用参考显示（只读 `FFLabel`/`Edit` 均可），不要把 `_desc` 当需要手填或入库的栏位。
2. 先确定参考表 `ref_table`，再设结果列 `ref_rtn`、键 `ref_fk`；换表后要重新补后三项。
3. `depend_field` 填画面上的真实源控件代号。主档常可写成 `表.字段` 让设计器带入 r.t 预设；浏览/别名控件可能是 `b_...`/`l_...`，以实际控件名为准。`correspon_key` 里用物理列名（不带表前缀、不带控件别名），固定常量用单引号，如 `'265',xmdc049`。
4. 按「画面源表达」和「被参考表列」列两行逐位对齐：

   | 场景 | `correspon_key`（源边） | `ref_fk`（参考表边） | `ref_dlang` | `ref_rtn` |
   |---|---|---|---|---|
   | 单键 | `xmdc006` | `oocal001` | `oocal002` | `oocal003` |
   | 多键 | `xmdcsite,xmdc028,xmdc029` | `inabsite,inab001,inab002` | 留空 | `inab003` |
   | 常量+键（ACC/SCC 常这样） | `'265',xmdc049` | `oocql001,oocql002` | `oocql003` | `oocql004` |

   这些形态在随仓库的标准 `axmt500` 表单规格/生成码中都有对应；生成器还会自动补 `ent`，不用为它多配常量。
5. 若要求「键必须存在，否则报消息/不存盘」，另配 `r.v` 或在保存前做检查；字段参考只负责显示说明，不负责拦截。若是下拉选值/弹窗选值，另配 SCC 或开窗 `r.q`。
6. 保存并重产（SPECRC3/F7）后，核对 `_desc` 声明类型、`AFTER FIELD` 的 `ap_ref_array2`、以及 browse/资料载入 SQL 的 `LEFT JOIN`；不要只看设计器有没有红框。多结果列可复用同一源键，但每个结果列都要有自己的 `_desc` 名称和参考条目。

## 常见错误与现象

| 错误 | 实际后果 |
|---|---|
| 目标控件不叫 `<源名>_desc`，或只有设定没有这个控件 | 生成器找不到接收控件，不生成参考代码；设计器仅提示无作用 |
| 把 `ref_dlang` 填成 `g_dlang`/`'zh_CN'` | 生成器会把它当列名拼进 WHERE，SQL 报列不存在 |
| 多语表不填 `ref_dlang` | 不追加语系；可能显示到别语或 JOIN 放大行数 |
| 非多语表照抄一个语系列 | 目标表没有该列会 SQL 错；不要把空值当「没填完」乱补 |
| 多键左右数量/顺序不一致，或把两边的 `ent` 顺序改乱 | 绑定值与目标键错配；JOIN 路径可能报 `ERROR(19)/(20)/(21)`（源字段数与映射字段数、占位符数与值数不匹配），动态查询路径运行时报参数/结果错误 |
| 常量不加单引号，或想写表达式/整段 SQL | 被当字段名；常量不生效，复杂条件不支持 |
| 以为参考字段会校验键存在 | 只 `SELECT` 结果并显示，查不到通常只是说明空；保存是否拦截另说 |
| 改了参考设定但旧 `_desc` 还带旧值/旧 SQL | 参考代码在加点区域，尤其曾手改时，重产前先检查旧 add-point 内容是否被保留 |

## 核心证据索引

- 设计器属性模型、默认值、自动带入与必填：[SpecReferenceNode.cs](<D:/我的项目/TT/.agents/docs/t100/designer-src/SpecDesignerCommon/ViewModel/SpecReferenceNode.cs>)
- 目标名 `_desc` 提示：[SpecPropertyEditor.xaml.cs:767-789](<D:/我的项目/TT/.agents/docs/t100/designer-src/SpecDesigner.SpecEditor/SpecPropertyEditor.xaml.cs#L767-L789>)
- 主档/单身参考节点构造：[sadzp030_tab.4gl](<D:/我的项目/TT/.agents/docs/t100/codegen/01-server/blueprint/sadzp030_tab.4gl>)
- 动态带值生成：[sadzp150_object.4gl:280-399](<D:/我的项目/TT/.agents/docs/t100/codegen/01-server/generator/sadzp150_object.4gl#L280-L399>)
- JOIN 生成：[sadzp150_object.4gl:1198-1434](<D:/我的项目/TT/.agents/docs/t100/codegen/01-server/generator/sadzp150_object.4gl#L1198-L1434>)
- 生成到 `AFTER FIELD` 加值点：[sadzp150_fieldchk.4gl:632-641](<D:/我的项目/TT/.agents/docs/t100/codegen/01-server/generator/sadzp150_fieldchk.4gl#L632-L641>)
- 现场生成示例：[axmt500_wf.4gl:20238-20246](<D:/APPS/TT Desktop/mirror/福联-超融合-1区/erp/axm/4gl/axmt500_wf.4gl#L20238-L20246>)、[axmt500_wf.4gl:43913-43931](<D:/APPS/TT Desktop/mirror/福联-超融合-1区/erp/axm/4gl/axmt500_wf.4gl#L43913-L43931>)
