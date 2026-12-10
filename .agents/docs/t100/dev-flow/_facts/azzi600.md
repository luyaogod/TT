> **状态：调研原始记录（未逐条复核）** —— 2026-12-11 由子代理从镜像源码提取，行数/行号/环境归属可能有偏差；正式结论以 01–06 与 FILE-INDEX 为准。azzi600/azzi650 的部分 `com/**` 行号取自 109prd 镜像。

# azzi600 系统分类码维护作业（SCC）事实清单

> 只做事实提取。凡未在本文件所读素材中出现的内容，一律进第 10 节，不在此处推断。
>
> **引用凡例**
> - `azzi600.4gl:NNNN` / `azzi600_01.4gl:NNNN`：可直接定位的行号，均已逐行读过。
> - `azzi600.42f:元素名`：XML 表单，按元素 `name` 定位（XML 无稳定行号；页/页签/控件的事实来自该文件）。
> - `azzi600.42s:标签键`：`.42s` 是**编译后的字符串表（二进制，NUL 分隔，无行号）**，按标签键定位；键→文本的配对来自字符串表本身（键与其值在 NUL 分隔序列中紧邻，如 `lbl_str1` 键为序列第 308 项、其值为第 309 项）。
> - 库函数分别读自 `cl_set_combo.4gl`、`cl_get.4gl`、`s_desc.4gl`、`cl_err.4gl`（见第 6、7、8 节各条）。
>
> **素材实际读取位置（只读，未修改）**
> - 主程序 / 子程序 / 42s / 42f：`D:\APPS\TT Desktop\mirror\福联测试tst\erp\azz\4gl\azzi600.4gl`、`…\4gl\azzi600_01.4gl`、`…\42s\zh_CN\azzi600.42s`、`…\42s\zh_CN\azzi600_01.42s`、`…\42f\azzi600.42f`、`…\42f\azzi600_01.42f`
> - 设计器侧：`D:\我的项目\TT\.agents\docs\t100\designer-src\T100Designer\SpecDesigner\Commands\MenuCommands.cs`、`D:\我的项目\TT\.agents\docs\t100\designer-src\SpecDesignerCommon\langs\zh-cn.xaml`
> - 库函数：`D:\我的项目\TT\.tmp-devflow\server\u1\toptst\com\lib\4gl\cl_set_combo.4gl`、`…\com\lib\4gl\cl_get.4gl`、`…\com\lib\4gl\cl_err.4gl`、`…\com\sub\4gl\s_desc.4gl`（「福联测试tst」镜像内没有 `com\` 目录，库代码只能从这份副本读）
> - 旁证程序：同一镜像下的 `…\erp\azz\4gl\azzi650.4gl`、`azzi920.4gl`、`…\erp\aap\4gl\aapi011.4gl`、`aapp141.4gl`、`aapp330.4gl`、`aapq110.4gl`、`aapq130.4gl`、`aapr110_k01.4gl`

---

## 1. 元信息

| 项 | 值 | 证据 |
|---|---|---|
| 主程序 | `azzi600.4gl`，8421 行 | `azzi600.4gl:1`–`azzi600.4gl:8421`（最后一段 `other_function` 于 8420 结束 `{</section>}`，函数体止于 `azzi600.4gl:8417`） |
| 是否 freestyle | 否（使用 Section 模板） | `azzi600.4gl:1` `#該程式未解開Section, 採用最新樣板產出!`；`azzi600.4gl:2` `#該程式非freestyle程式!` |
| 样板 | a00 模板 Version:3 | `azzi600.4gl:4` |
| SD/PR 版次 | SD 0011（2022-09-30 10:55:14）、PR 0011（2022-09-30 11:03:04） | `azzi600.4gl:5` |
| 客制版次 | 全 0000（1900-01-01），即本环境未登记客制版次 | `azzi600.4gl:6` |
| Build | 001010 | `azzi600.4gl:7` |
| Filename | azzi600 | `azzi600.4gl:8` |
| Description | 系統分類碼維護作業(SCC) | `azzi600.4gl:9` |
| Creator | 00845（2013-06-01 00:00:00） | `azzi600.4gl:10` |
| Modifier | 16584 -SD/PR- 16584 | `azzi600.4gl:11` |
| 用途（一句话） | 维护「系统分类码 SCC」主档与其分类值、以及两者的多语言说明/助记码，并提供 SCC 是否被程序使用中的检查与状态码同步工具。 | `azzi600.4gl:9`、`azzi600.4gl:4287`（SCC 使用检查）、`azzi600.4gl:1180`（同步工具入口） |

程序内登记的修改记录（关键 3 条，均影响 SCC 编号规则）：

- `azzi600.4gl:18` `#160516-00008#1 … 調整系統分類碼是否有落在模組標定的範圍區間內判斷方法`
- `azzi600.4gl:22` `#190401-00028#1 … 行业别命名规则调整:按照gzcl_t设定的范围进行带值、检核`
- `azzi600.4gl:23` `#200406-00010#27 2022/09/30 by 16584  隱藏助記碼欄位`

子程序 `azzi600_01.4gl`：499 行，freestyle（`azzi600_01.4gl:2` `#該程式為freestyle程式!`），描述 `同步資料`（`azzi600_01.4gl:9`），SD 版次 0001（2014-07-28）（`azzi600_01.4gl:5`）。

---

## 2. 入口与画面

### 2.1 菜单 / 别名 / 程序号

| 项 | 值 | 证据 |
|---|---|---|
| 程序号 | `azzi600` | `azzi600.4gl:8`；`azzi600.42f:Form`（`name="azzi600.tmp"`、`text="azzi600"`） |
| 设计器菜单文案 | `系统分类码维护作业（azzi600）` | `zh-cn.xaml:78`（`x:Key="menu_azzi600"`） |
| 设计器命令 → 执行 | `MenuCommands.Executedazzi600` → `ConnectionManager.RunProgram("azzi600")` | `MenuCommands.cs:1497`–`MenuCommands.cs:1500` |
| 画面窗体来源 | `cl_ap_formpath('azz',g_code)`，`g_code` = 程式编号（`gzza001`） | `azzi600.4gl:306`；`top_global.inc:14` |
| 独立传入参数/别名定义 | 无（`azzi600.signature` 段为空） | `azzi600.4gl:7754`–`azzi600.4gl:7757` |
| 外部参数查询 | 仅取 `g_argv[01]` 当 `gzca001` 过滤条件 | `azzi600.4gl:7281`–`azzi600.4gl:7282` |

### 2.2 页面（Page）与页签

表单以 `Folder name="master"` 承载 2 个 Page（`azzi600.42f:master`）：

| Page | 42s 页标题 | 证据 |
|---|---|---|
| `page_1`（`master_folder_page`） | 基本项目 | `azzi600.42f:master_folder_page` → `LStr text="page_1"`；`azzi600.42s:page_1` = 基本项目 |
| `page_info`（`master_folder_page_info`） | 异动资讯 | `azzi600.42f:master_folder_page_info` → `LStr text="page_info"`；`azzi600.42s:page_info` = 异动资讯 |

另有 4 个以 `tabName` 标识的区域（`azzi600.42f` 各 Table 的 `tabName` 属性）：

| tabName | 承载内容 | 证据 |
|---|---|---|
| `s_queryplan` | 查询方案树（框架） | `azzi600.42f:s_queryplan`（`tabName="s_queryplan"`） |
| `s_relateapps` | 相关应用树（框架） | `azzi600.42f:s_relateapps` |
| `s_browse` | 左侧浏览清单 | `azzi600.42f:s_browse`；`azzi600.4gl:598` `DISPLAY ARRAY g_browser TO s_browse.*` |
| `s_detail1` | 单身（分类值）清单 | `azzi600.42f:s_detail1`；`azzi600.4gl:625` `DISPLAY ARRAY g_gzcb_d TO s_detail1.*`、`azzi600.4gl:4300` `INPUT ARRAY g_gzcb_d FROM s_detail1.*` |

### 2.3 page_1（基本项目）控件清单

| 控件（列名） | 中文标签（42s 逐字） | 字段/来源 | 控件类型·类型·必填 | 证据 |
|---|---|---|---|---|
| `gzca004` | 模块 | `gzca_t.gzca004` | ComboBox · VARCHAR(10) · 是 | `azzi600.42f:lbl_gzca004`；`azzi600.42s:lbl_gzca004` |
| `gzca001` | 系统分类码 | `gzca_t.gzca001` | ButtonEdit · **INTEGER** · 是 | `azzi600.42f:lbl_gzca001`；`azzi600.42s:lbl_gzca001` |
| `gzcal003` | 说明 | `gzcal_t.gzcal003` | ButtonEdit · VARCHAR(500) | `azzi600.42s:lbl_gzcal003`；`azzi600.4gl:62` |
| `gzcal004` | 助记码 | `gzcal_t.gzcal004` | ButtonEdit · VARCHAR(10) | `azzi600.42s:lbl_gzcal004`；`azzi600.4gl:63` |
| `gzca002` | 系统标准 | `gzca_t.gzca002` | CheckBox · VARCHAR(1) · 是 | `azzi600.42s:lbl_gzca002` |
| `gzca003` | 备注 | `gzca_t.gzca003` | TextEdit · VARCHAR(4000) | `azzi600.42s:lbl_gzca003` |
| `gzcastus` | （**无 42s 标签**） | `gzca_t.gzcastus` | ComboBox · VARCHAR(10) · 是 | `azzi600.42f:master_grid_state_group` 内 ComboBox；42s 中不存在 `lbl_gzcastus` |
| `lbl_str6` / `lbl_str1` / `lbl_str2` / `lbl_str3` | 见第 4 节 | 静态 Label（画面说明文字） | Label | `azzi600.42f:lbl_str6`…`lbl_str3`（posX=43/56） |
| `lbl_str7` / `lbl_str4` / `lbl_str5` | 见第 4 节 | 静态 Label（画面说明文字） | Label | `azzi600.42f:lbl_str7`（posY=3,posX=43）、`lbl_str4`/`lbl_str5`（posX=56） |

### 2.4 page_info（异动资讯）控件清单

| 群组（42s 标签） | 控件（列名） | 中文标签（42s 逐字） | 证据 |
|---|---|---|---|
| `group_belong`（资料归属） | `gzcaownid` | 资料所有者 | `azzi600.42s:lbl_ownid`；`azzi600.42f:group_belong` |
| `group_belong` | `gzcaowndp` | 资料所有部门 | `azzi600.42s:lbl_owndp` |
| `group_belong` | `gzcacrtid` | 资料录入者 | `azzi600.42s:lbl_crtid` |
| `group_belong` | `gzcacrtdp` | 资料录入部门 | `azzi600.42s:lbl_crtdp` |
| `group_belong` | `gzcacrtdt` | 资料录入日期 | `azzi600.42s:lbl_crtdt` |
| `group_stateinfo`（资料异动） | `gzcamodid` | 最近更改者 | `azzi600.42s:lbl_modid`；`azzi600.42f:group_stateinfo` |
| `group_stateinfo` | `gzcamoddt` | 最近更改日期 | `azzi600.42s:lbl_moddt` |

（`group_state` 是 `group_stateinfo` 的 `LStr` 值，故页签组标题显示「资料异动」：`azzi600.42f:group_stateinfo`。）

### 2.5 单身 `s_detail1` 控件清单（分类值）

| 控件（列名） | 中文标签（42s 逐字） | 物理来源 | 控件类型·类型·必填 | 证据 |
|---|---|---|---|---|
| `gzcb002` | 系统分类码值 | `gzcb_t.gzcb002` | Edit · VARCHAR(10) · 是 | `azzi600.42s:lbl_gzcb002`；`azzi600.4gl:83` |
| `gzcbl004` | 说明 | `gzcbl_t.gzcbl004`（多语言） | ButtonEdit · VARCHAR(500) | `azzi600.42s:lbl_gzcbl004`；`azzi600.4gl:84` |
| `gzcbl005` | 助记码 | `gzcbl_t.gzcbl005`（多语言） | ButtonEdit · VARCHAR(10) | `azzi600.42s:lbl_gzcbl005`；`azzi600.4gl:85` |
| `gzcbl006` | 应用说明 | `gzcbl_t.gzcbl006`（多语言） | ButtonEdit · VARCHAR(500) | `azzi600.42s:lbl_gzcbl006`；`azzi600.4gl:86` |
| `gzcb013` | 客制 | `gzcb_t.gzcb013` | CheckBox · VARCHAR(1) · 是 | `azzi600.42s:lbl_gzcb013`；`azzi600.4gl:87` |
| `gzcb012` | 选项顺序 | `gzcb_t.gzcb012` | Edit · VARCHAR(40) · 是 | `azzi600.42s:lbl_gzcb012`；`azzi600.4gl:88` |
| `gzcb015` | 库存异动分类 | `gzcb_t.gzcb015` | ComboBox · VARCHAR(10) | `azzi600.42s:lbl_gzcb015`；`azzi600.4gl:89` |
| `gzcb003` | 系统应用字段一 | `gzcb_t.gzcb003` | Edit · VARCHAR(40) | `azzi600.42s:lbl_gzcb003`；`azzi600.4gl:90` |
| `gzcb004` | 系统应用字段二 | `gzcb_t.gzcb004` | Edit · VARCHAR(40) | `azzi600.42s:lbl_gzcb004`；`azzi600.4gl:91` |
| `gzcb005` | 系统应用字段三 | `gzcb_t.gzcb005` | Edit · VARCHAR(40) | `azzi600.42s:lbl_gzcb005`；`azzi600.4gl:92` |
| `gzcb006` | 系统应用字段四 | `gzcb_t.gzcb006` | Edit · VARCHAR(40) | `azzi600.42s:lbl_gzcb006`；`azzi600.4gl:93` |
| `gzcb007` | 系统应用字段五 | `gzcb_t.gzcb007` | Edit · VARCHAR(40) | `azzi600.42s:lbl_gzcb007`；`azzi600.4gl:94` |
| `gzcb008` | 系统应用字段六 | `gzcb_t.gzcb008` | Edit · VARCHAR(40) | `azzi600.42s:lbl_gzcb008`；`azzi600.4gl:95` |
| `gzcb009` | 系统应用字段七 | `gzcb_t.gzcb009` | Edit · VARCHAR(40) | `azzi600.42s:lbl_gzcb009`；`azzi600.4gl:96` |
| `gzcb010` | 系统应用字段八 | `gzcb_t.gzcb010` | Edit · VARCHAR(40) | `azzi600.42s:lbl_gzcb010`；`azzi600.4gl:97` |
| `gzcb011` | 系统应用字段九 | `gzcb_t.gzcb011` | Edit · VARCHAR(40) | `azzi600.42s:lbl_gzcb011`；`azzi600.4gl:98` |
| `gzcb014` | 备注 | `gzcb_t.gzcb014` | TextEdit · VARCHAR(500) | `azzi600.42s:lbl_gzcb014`；`azzi600.4gl:99` |

### 2.6 浏览清单 `s_browse` 列

| 列名 | 中文标签 | 证据 |
|---|---|---|
| `b_statepic` | （无标签，状态图） | `azzi600.42f:formonly.b_statepic`（Image）；`azzi600.4gl:104` |
| `b_gzca001` | 系统分类码 | `azzi600.42s:lbl_gzca001`；`azzi600.4gl:105` |
| `b_gzca001_desc` | 说明 | `azzi600.42s:lbl_gzca001_desc`；`azzi600.4gl:106` |
| `b_gzca002` | 系统标准 | `azzi600.42s:lbl_gzca002`；`azzi600.4gl:107` |

---

## 3. 数据表与关键字段

| 表 | 角色 | 关联键 | 本程序读的位置 | 本程序写的位置 |
|---|---|---|---|---|
| `gzca_t` | SCC 主档（分类码单头） | `gzca001`（PK）；`gzca004` 模块 | 锁单头游标 `azzi600.4gl:266`–`azzi600.4gl:268`；单笔重读 `azzi600.4gl:277`–`azzi600.4gl:290`；清单 SQL `azzi600.4gl:1303`–`azzi600.4gl:1325`、`azzi600.4gl:1387`–`azzi600.4gl:1415`；重复检查 `azzi600.4gl:3886`；带号取 max/min `azzi600.4gl:7945`、`azzi600.4gl:7969`、`azzi600.4gl:7983`–`azzi600.4gl:7992`；模块区间 `azzi600.4gl:8224`–`azzi600.4gl:8226`；取号验证 `azzi600.4gl:3889` | INSERT `azzi600.4gl:4136`；UPDATE 全栏位 `azzi600.4gl:4217`；UPDATE 状态/修改者 `azzi600.4gl:3464`、`azzi600.4gl:7535`；DELETE `azzi600.4gl:6284` |
| `gzcal_t` | SCC 主档多语言（说明/助记码） | `gzcal001`=gzca001、`gzcal002`=语言别 | 清单 desc `azzi600.4gl:1399`、`azzi600.4gl:1408`；带值 `azzi600.4gl:3730`、`azzi600.4gl:5730` | 多语言增改 `azzi600.4gl:4173`、`azzi600.4gl:4256`（`cl_multitable`）；DELETE `azzi600.4gl:6303`；`azzi600.4gl:6386`（`cl_multitable_delete`） |
| `gzcb_t` | SCC 分类值 | `gzcb001`=gzca001、`gzcb002`=分类值（联合 PK） | 单身填充 `azzi600.4gl:6488`–`azzi600.4gl:6540`；笔数/重复 `azzi600.4gl:4566`、`azzi600.4gl:4958`；取 max(gzcb012) `azzi600.4gl:4542`；SCC `4` 的区间 `azzi600.4gl:7964`–`azzi600.4gl:7966`、`azzi600.4gl:8224`；下拉来源 `cl_set_combo.4gl:120`–`cl_set_combo.4gl:128` | INSERT `azzi600.4gl:6712`（`azzi600_insert_b`）；UPDATE `azzi600.4gl:5388`、`azzi600.4gl:6806`（`azzi600_update_b`）；单笔 DELETE `azzi600.4gl:6647`（`azzi600_delete_b`）；整头 DELETE `azzi600.4gl:6321` |
| `gzcbl_t` | 分类值多语言（说明/助记码/应用说明） | `gzcbl001`=gzcb001、`gzcbl002`=gzcb002、`gzcbl003`=语言别 | 单身填充 join `azzi600.4gl:6493`、`azzi600.4gl:6516`；清单 join `azzi600.4gl:1313`、`azzi600.4gl:1396`；逐笔带值 `azzi600.4gl:4321`、`azzi600.4gl:4447`、`azzi600.4gl:5554`、`azzi600.4gl:5795`、`azzi600.4gl:6554` | INSERT `azzi600.4gl:4653`（只写 5 栏 `gzcb001,gzcb002,gzcbl003,gzcbl004,gzcbl005`，`gzcbl006` 不在内）；`cl_multitable` `azzi600.4gl:4637`、`azzi600.4gl:5448`；`cl_multitable_delete` `azzi600.4gl:4754`、`azzi600.4gl:6407`；key 变更 `azzi600.4gl:3539`、`azzi600.4gl:6859`；整批复制 `azzi600.4gl:6099`–`azzi600.4gl:6120`；DELETE `azzi600.4gl:6340` |
| `gzcl_t` | 行业别编号区间（起/迄） | `gzcl001`=行业别代号（`g_topind`）、`gzcl002` 排序、`gzcl004` 起始、`gzcl005` 截止 | `azzi600.4gl:7906`–`azzi600.4gl:7907`（定义）、`azzi600.4gl:7923`–`azzi600.4gl:7926`（`SELECT gzcl004,gzcl005 FROM gzcl_t WHERE gzcl001=? ORDER BY gzcl002`） | 无写入 |
| `gzzq_t` | ACTION 动词多语言说明（**不是**「使用中」表） | `gzzq001`=`'standard'`、`gzzq002`=action id（取 `gzcb004`）、`gzzq003`=资料语言别 → `gzzq004` | `azzi600.4gl:8153`–`azzi600.4gl:8157` | 无写入 |

补充事实（表类定义，非读写）：

- 单头记录型别 19 个字段（`gzca_t` 12 栏 + `gzcal_t` 2 栏 + 5 个 `*_desc` 显示栏，desc 分别取自 `ooag_t`/`ooefl_t`）：`azzi600.4gl:59`–`azzi600.4gl:79`。
- 单身记录型别 17 个字段（`gzcb_t` 14 栏 + `gzcbl_t` 3 栏）：`azzi600.4gl:82`–`azzi600.4gl:100`。
- 多语言暂存记录分别对应 `gzcal_t`/`gzcbl_t` 的全部语言相关栏位：`azzi600.4gl:136`–`azzi600.4gl:148`。

---

## 4. 编号规则（重点）

### 4.1 `.42s` 里 `lbl_str1`~`lbl_str5` 的原文（逐字，含全角标点与空格）

```text
lbl_str1 = 集团/研发：1~2000，进销存：2001~4000，制造：4001~6000
lbl_str2 = 流通：6001~8000，财务：8001~10000
lbl_str3 = 其他小模块：16001~18000，客制：18001~20000，行业别：20001~50000
lbl_str4 = 数值形态：标准（1~100）   客制（>100）
lbl_str5 = 文本形态：标准（非c_开头）  客制（c_开头）
```

两个标题行：

```text
lbl_str6 = 系统分类码范围说明：
lbl_str7 = 单身分类值范围说明：
```

证据：`azzi600.42s:lbl_str1`、`azzi600.42s:lbl_str2`、`azzi600.42s:lbl_str3`、`azzi600.42s:lbl_str4`、`azzi600.42s:lbl_str5`、`azzi600.42s:lbl_str6`、`azzi600.42s:lbl_str7`。

画面位置（决定每行说明管哪一栏）：

| 标签 | posY | posX | 证据 |
|---|---|---|---|
| `lbl_gzca004`（模块） | 0 | 1 | `azzi600.42f:lbl_gzca004` |
| `lbl_str6`（系统分类码范围说明：） | 0 | 43 | `azzi600.42f:lbl_str6` |
| `lbl_str1` | 0 | 56 | `azzi600.42f:lbl_str1` |
| `lbl_gzca001`（系统分类码） | 1 | 1 | `azzi600.42f:lbl_gzca001` |
| `lbl_str2` | 1 | 56 | `azzi600.42f:lbl_str2` |
| `lbl_gzcal003`（说明） | 2 | 1 | `azzi600.42f:lbl_gzcal003` |
| `lbl_str3` | 2 | 56 | `azzi600.42f:lbl_str3` |
| `lbl_gzcal004`（助记码） | 3 | 1 | `azzi600.42f:lbl_gzcal004` |
| `lbl_str7`（单身分类值范围说明：） | 3 | 43 | `azzi600.42f:lbl_str7` |
| `lbl_str4` | 3 | 56 | `azzi600.42f:lbl_str4` |
| `lbl_str5` | 4 | 56 | `azzi600.42f:lbl_str5` |
| `lbl_gzca003`（备注） | 5 | 1 | `azzi600.42f:lbl_gzca003` |

即：`lbl_str6`+`lbl_str1/2/3` 是「系统分类码」的说明块（与模块/系统分类码同一水平带），`lbl_str7`+`lbl_str4/5` 是「单身分类值」的说明块。

### 4.2 源码里真正执行的校验（硬校验只有 3 条）

1. **全域区间 1~50000**（模板 a15 产出，注释原文「確認欄位值在特定區間內」）：

```text
azzi600.4gl:3874  #應用 a15 樣板自動產生(Version:3)
azzi600.4gl:3875  #確認欄位值在特定區間內
azzi600.4gl:3876  IF NOT cl_ap_chk_range(g_gzca_m.gzca001,"1","1","50000","1","azz-00087",1) THEN
azzi600.4gl:3877     NEXT FIELD gzca001
azzi600.4gl:3878  END IF
```

2. **按模块区间校验**（区间来自 SCC `4` 的两栏 `gzcb004`/`gzcb005`），失败报 `azz-00600`：

```text
azzi600.4gl:3889  IF NOT azzi600_chk_gzca001(g_gzca_m.gzca001,g_gzca_m.gzca004) THEN
azzi600.4gl:3890     NEXT FIELD CURRENT
```

```text
azzi600.4gl:8224  SELECT gzcb004,gzcb005 INTO lc_gzcb004,lc_gzcb005 FROM gzcb_t
azzi600.4gl:8225   WHERE gzcb001 = '4'
azzi600.4gl:8226    AND gzcb002 = p_gzca004;
azzi600.4gl:8228  IF p_gzca001 < lc_gzcb004 OR p_gzca001 > lc_gzcb005 THEN
azzi600.4gl:8229     LET r_success = FALSE
azzi600.4gl:8232     LET g_errparam.code   = "azz-00600"
azzi600.4gl:8234     LET g_errparam.replace[1] = lc_gzcb004 CLIPPED
azzi600.4gl:8235     LET g_errparam.replace[2] = lc_gzcb005 CLIPPED
```

3. **不可重复**（`gzca001` 全域唯一，报 `std-00004`）：

```text
azzi600.4gl:3886  IF NOT ap_chk_notDup("","SELECT COUNT(*) FROM gzca_t WHERE "||"gzca001 = '"||g_gzca_m.gzca001 ||"'",'std-00004',0) THEN
azzi600.4gl:3887     NEXT FIELD CURRENT
```

### 4.3 带号（自动取号）规则

函数 `azzi600_gzca004_def_gzca001(p_gzca004)`（`azzi600.4gl:7899`–`azzi600.4gl:8135`）：

- 先给 `r_gzca001 = 0`（`azzi600.4gl:7915`）。
- **模块 = `8`（行业别）走 `gzcl_t` 区间**：`azzi600.4gl:7918`–`azzi600.4gl:7961`（`WHERE gzcl001 = g_topind ORDER BY gzcl002 ASC`，`azzi600.4gl:7923`–`azzi600.4gl:7926`；逐区间取 `MAX(gzca001)`，空则取起始值，未到上限则 +1：`azzi600.4gl:7945`–`azzi600.4gl:7959`）。
- **其余模块走 SCC `4` 的 `gzcb004/gzcb005` 区间**：`azzi600.4gl:7964`–`azzi600.4gl:7966`，取 `max(gzca001)+1`（`azzi600.4gl:7969`–`azzi600.4gl:7977`），超上限再找区间内空号（`azzi600.4gl:7980`–`azzi600.4gl:8000`）。
- 旧的一套硬编码区间（1~2000 / 2001~4000 / 4001~6000 / 6001~8000 / 8001~10000 / 16001~18000 / 18001~20000 / 20001~50000）**已整段注释**：`azzi600.4gl:8004`–`azzi600.4gl:8133`。
- 同样的硬编码 CASE 在 `azzi600_chk_gzca001` 中也被注释掉（`azzi600.4gl:8184`–`azzi600.4gl:8220`），改为读 SCC `4`（`azzi600.4gl:8222` 注释 `#160516-00008 #1 add by jrg542`）。

调用点：`BEFORE FIELD gzca001` 空值时带号（`azzi600.4gl:3907`–`azzi600.4gl:3911`）；模块变更后带号（`azzi600.4gl:3815`–`azzi600.4gl:3855`、`azzi600.4gl:3862`–`azzi600.4gl:3868`）；行业别环境自动切模块 `8` 并带号（`azzi600.4gl:3790`–`azzi600.4gl:3797`）。

### 4.4 数值形态 vs 文本形态（`c_` 前缀）：**是画面提示，不是硬校验**

| 判定 | 证据 |
|---|---|
| `lbl_str4`/`lbl_str5` 是静态 `Label`，程序从未引用（无 `DISPLAY`/`cl_set_comp_visible` 等对其操作） | `azzi600.42f:lbl_str4`、`azzi600.42f:lbl_str5`（Label 元素，无 colName） |
| `azzi600.4gl` 全文 8421 行**没有任何 `c_` 字面量**；与 `gzcb002` 相关的校验只有「重复检查」（`azzi600.4gl:4803`–`azzi600.4gl:4830`）与「笔数检查」（`azzi600.4gl:4566`–`azzi600.4gl:4569`），没有按值大小（1~100 / >100）或前缀的检查 | 全文检索 `c_` 命中 0；上述两处校验内容如上 |
| 分类码本身是数值：`gzca001` 控件类型 INTEGER | `azzi600.42f:gzca001`（ButtonEdit, sqlType=`INTEGER`, 必填） |
| 能承载文本形态的是分类值：`gzcb002` 为 VARCHAR(10) | `azzi600.42f:gzcb002`（Edit, `VARCHAR(10)`, 必填） |
| 数值/客制的真正标记是旗标栏，不是值本身：`gzca002`（系统标准 Y/N）、`gzcb013`（客制 s/c） | `azzi600.42s:lbl_gzca002`、`azzi600.42s:lbl_gzcb013`；写入 `azzi600.4gl:3178`、`azzi600.4gl:4510`、`azzi600.4gl:4539`–`azzi600.4gl:4541` |

### 4.5 模块（`gzca004`）取值

- 下拉绑定：`azzi600.4gl:378` `CALL cl_set_combo_scc('gzca004','4')` → 选项来自 SCC `4` 的分类值（机制见第 7 节）。
- 注释掉的旧 CASE 给出 1~8 与模块名的对应：1 集團/研發、2 進銷存、3 製造、4 流通、5 財務、6 其它小模組、7 User自定、8 行業別（`azzi600.4gl:8184`–`azzi600.4gl:8209`）。
- 现行代码里对模块号的硬编码只有：`7`（User 自定，客制环境预设，`azzi600.4gl:3187`、`azzi600.4gl:3799`、`azzi600.4gl:3828`、`azzi600.4gl:5921`）、`8`（行业别，`azzi600.4gl:3791`、`azzi600.4gl:3838`、`azzi600.4gl:7918`）、`'24'`（库存异动分类开关，`azzi600.4gl:3102`）、`'13','17','50'`（状态码类 SCC，`azzi600.4gl:4454`、`azzi600.4gl:6560`、`azzi600_01.4gl:183`）。

---

## 5. 新建一个分类码的完整流程

### 5.1 单头新增

| 步 | 动作 | 证据 |
|---|---|---|
| 1 | `ON ACTION insert` → 权限 `cl_auth_chk_act("insert")` → `azzi600_insert()` | `azzi600.4gl:1070`–`azzi600.4gl:1078` |
| 2 | 清画面/清单/单身数组，`INITIALIZE g_gzca_m.*`，`g_master_insert=FALSE`，开事务 | `azzi600.4gl:3142`–`azzi600.4gl:3158` |
| 3 | 公版预设：`gzcaownid=g_user`、`gzcaowndp=g_dept`、`gzcacrtid/gzcamodid=g_user`、`gzca*dt=cl_get_current()`、`gzcastus='Y'` | `azzi600.4gl:3162`–`azzi600.4gl:3169` |
| 4 | 单头预设：`gzca002='Y'`（标准环境）；客制环境 `gzca002='N'`、`gzca004='7'` | `azzi600.4gl:3178`、`azzi600.4gl:3183`–`azzi600.4gl:3188` |
| 5 | 备份旧值 `g_gzca_m_t`/`g_gzca_m_o`，进入 `azzi600_input("a")` | `azzi600.4gl:3192`–`azzi600.4gl:3209` |
| 6 | `INPUT BY NAME` 单头 7 栏 | `azzi600.4gl:3715`–`azzi600.4gl:3716` |
| 7 | `BEFORE INPUT` 开 `azzi600_cl`（`FOR UPDATE` 锁）并 `FETCH` | `azzi600.4gl:3742`–`azzi600.4gl:3772`；SQL 定义 `azzi600.4gl:266`–`azzi600.4gl:274` |
| 8 | `AFTER FIELD gzca004`：环境×模块限制 + 重新带号 | `azzi600.4gl:3815`–`azzi600.4gl:3855` |
| 9 | `AFTER FIELD gzca001`：区间(1~50000) → 重复 → 模块区间 | `azzi600.4gl:3873`–`azzi600.4gl:3893` |
| 10 | `AFTER INPUT`（`p_cmd<>'u'`）：取资料归属 → `INSERT INTO gzca_t` 12 栏 | `azzi600.4gl:4122`、`azzi600.4gl:4132`–`azzi600.4gl:4137` |
| 11 | 写单头多语言 `gzcal_t`（键 `gzcal001`=`gzca001`、`gzcal002`=`g_dlang`；值 `gzcal003` 说明、`gzcal004` 助记码） | `azzi600.4gl:4158`–`azzi600.4gl:4178`（`cl_multitable` 在 `azzi600.4gl:4173`） |
| 12 | 若为「复制新增」（`l_cmd_t='r'`）→ 连带复制单身与其多语言 | `azzi600.4gl:4193`–`azzi600.4gl:4198` |
| 13 | `g_master_insert=TRUE`、`p_cmd='u'`（离开单头后视为修改） | `azzi600.4gl:4204`–`azzi600.4gl:4206`；注释同义 `azzi600.4gl:3784`–`azzi600.4gl:3785` |
| 14 | 事务收尾 `s_transaction_end('Y','0')`、刷新清单、通报讯息中心 | `azzi600.4gl:3244`、`azzi600.4gl:3270`、`azzi600.4gl:3305` |

### 5.2 单身新增 / 复制

| 步 | 动作 | 证据 |
|---|---|---|
| 1 | 单身数组填充（含 `gzcbl_t` 说明，按 `gzcbl003 = g_dlang`） | `azzi600.4gl:6512`–`azzi600.4gl:6517`、`azzi600.4gl:6539`–`azzi600.4gl:6556` |
| 2 | `BEFORE INSERT`：清当前列、预设 `gzcb013='s'`、客制环境强制 `'c'`、`gzcb012 = MAX(gzcb012)+10`（空则 10，格式 `"&&&&"`） | `azzi600.4gl:4504`–`azzi600.4gl:4546` |
| 3 | `AFTER INSERT`：先查重复（`COUNT(1)`），重复报 `std-00006` 并 `CANCEL INSERT` | `azzi600.4gl:4566`–`azzi600.4gl:4596` |
| 4 | 写 `gzcb_t`：`azzi600_insert_b('gzcb_t',gs_keys,"'1'")`（15 栏：`gzcb001,gzcb002` + `gzcb013,gzcb012,gzcb015,gzcb003..gzcb011,gzcb014`） | `azzi600.4gl:4579`–`azzi600.4gl:4582`；SQL `azzi600.4gl:6712`–`azzi600.4gl:6720` |
| 5 | 写 `gzcbl_t` 多语言：先 `cl_multitable`（值 `gzcbl004/005/006`），再补 `INSERT INTO gzcbl_t VALUES(...)` | `azzi600.4gl:4637`、`azzi600.4gl:4653` |
| 6 | 复制上一笔（`ON ACTION controlo`）：整列 `.*` 复制、只清 `gzcb002` | `azzi600.4gl:5530`–`azzi600.4gl:5554` |
| 7 | 整张单复制（`ON ACTION reproduce`）：先清 `gzca001`，再走 `azzi600_input("r")`；单头写入后由 `azzi600_detail_reproduce()` 用 TEMP TABLE 复制 `gzcb_t` 与 `gzcbl_t` | `azzi600.4gl:5890`–`azzi600.4gl:5893`、`azzi600.4gl:5942`、`azzi600.4gl:4193`–`azzi600.4gl:4198`；`azzi600.4gl:6028`–`azzi600.4gl:6056`、`azzi600.4gl:6092`–`azzi600.4gl:6120` |
| 8 | 客制环境复制时把 `gzcb013` 改写为 `'c'` | `azzi600.4gl:6049`–`azzi600.4gl:6052` |

### 5.3 修改 / 删除

| 函数 | 做什么 | 证据 |
|---|---|---|
| `azzi600_modify()`（`azzi600.4gl:3315`） | 备份旧值→检查 `gzca001` 非空（`std-00003`）→`azzi600_chk_data_exist_pre` 确认资料存在（`-100`）→`OPEN azzi600_cl` 锁→`azzi600_action_chk()`→`azzi600_input("u")`→`UPDATE gzca_t` 全栏位→key 变更时改单身 FK 与多语言 key→刷新清单→讯息中心 | `azzi600.4gl:3334`–`azzi600.4gl:3351`、`azzi600.4gl:3358`–`azzi600.4gl:3375`、`azzi600.4gl:3408`、`azzi600.4gl:3455`、`azzi600.4gl:4217`–`azzi600.4gl:4219`、`azzi600.4gl:3488`–`azzi600.4gl:3500`、`azzi600.4gl:3539`、`azzi600.4gl:3579`、`azzi600.4gl:3588` |
| `azzi600_delete()`（`azzi600.4gl:6165`） | 检查 key→锁单头→`azzi600_action_chk()`→**SCC 使用中检查**→确认删除（`cl_ask_del_master`）→客制环境不可删标准码（`azz-00050`）→删相关文件→逐表 DELETE（gzca_t / gzcal_t / gzcb_t / gzcbl_t）→写删除历程→多语言再删一次→刷新 | `azzi600.4gl:6182`–`azzi600.4gl:6200`、`azzi600.4gl:6232`、`azzi600.4gl:6246`、`azzi600.4gl:6252`、`azzi600.4gl:6255`–`azzi600.4gl:6265`、`azzi600.4gl:6274`、`azzi600.4gl:6284`、`azzi600.4gl:6303`、`azzi600.4gl:6321`、`azzi600.4gl:6340`、`azzi600.4gl:6360`–`azzi600.4gl:6366`、`azzi600.4gl:6386`、`azzi600.4gl:6407` |
| `azzi600_insert_b`（`azzi600.4gl:6686`） | 把当前单身列写入 `gzcb_t`（15 栏），`ps_page="'1'"` 时不插数组元素 | `azzi600.4gl:6707`–`azzi600.4gl:6735` |
| `azzi600_delete_b`（`azzi600.4gl:6622`） | 按 `gzcb001+gzcb002` 删单笔 `gzcb_t` | `azzi600.4gl:6647`–`azzi600.4gl:6649` |
| `azzi600_update_b`（`azzi600.4gl:6758`） | key 未变则直接返回；变则 `UPDATE gzcb_t` 全栏位并同步 `gzcbl_t` key | `azzi600.4gl:6783`–`azzi600.4gl:6794`、`azzi600.4gl:6806`–`azzi600.4gl:6814`、`azzi600.4gl:6859` |
| `azzi600_key_update_b`（`azzi600.4gl:6890`）/ `azzi600_key_delete_b`（`azzi600.4gl:6916`） | 上层单身 key 变动后修正/删除下层单身 key | 声明见 `azzi600.4gl:6890`、`azzi600.4gl:6916`；调用 `azzi600.4gl:4739`、`azzi600.4gl:5490` |
| `azzi600_lock_b`（`azzi600.4gl:6944`）/ `azzi600_unlock_b`（`azzi600.4gl:6996`） | 单身列锁定/解锁（`FOR UPDATE` 游标 `azzi600.4gl:3669`） | 调用 `azzi600.4gl:4414`、`azzi600.4gl:5511` |
| `azzi600_action_chk`（`azzi600.4gl:7847`） | 修改/删除前的动作闸门；本环境**恒为 TRUE**（无客制 add-point 内容） | `azzi600.4gl:7855`–`azzi600.4gl:7859` |

### 5.4 `gzzq_t` 在本程序的作用（**不是**「使用中」）

唯一用途：SCC `13/17/50`（状态码类）的「系统应用字段三」显示 ACTION 动词的多语言说明。

```text
azzi600.4gl:8138  # Descriptions...: SCC13,17,50的狀態碼在單身的系統應用欄位三顯示action id多語言說明
azzi600.4gl:8153  SELECT gzzq004 INTO r_gzzq004
azzi600.4gl:8154    FROM gzzq_t
azzi600.4gl:8155   WHERE gzzq001 = 'standard'
azzi600.4gl:8156     AND gzzq002 = p_gzcb004
azzi600.4gl:8157     AND gzzq003 = g_dlang
```

消费点：`azzi600.4gl:4454`–`azzi600.4gl:4455`（单身 BEFORE ROW）、`azzi600.4gl:6560`–`azzi600.4gl:6561`（单身填充），结果写入 `gzcb005`（系统应用字段三）。

「使用中」的真实实现是 **grep 源码**，与 `gzzq_t` 无关：`azzi600_scc_use_chk(p_type,p_gzca001,p_gzcb002)`（`azzi600.4gl:8287`–`azzi600.4gl:8417`），详见第 9 节第 4 条。

---

## 6. 同步工具 azzi600_01

### 6.1 入口与窗体

| 项 | 值 | 证据 |
|---|---|---|
| 入口 | `ON ACTION syn_status` → `CALL azzi600_01_synchro_status()` | `azzi600.4gl:1175`–`azzi600.4gl:1183` |
| 窗体 | `OPEN WINDOW w_azzi600_01_syn WITH FORM cl_ap_formpath("azz","azzi600_01")` | `azzi600_01.4gl:97` |
| 标题文案 | `请选择要同步的系统分类码和系统分类值` | `azzi600_01.42s:lbl_system_type_code_synchro` |

### 6.2 同步什么：**分类值（`gzcb002`）→ 状态码设定档 `gzcc_t`**

| 事实 | 证据 |
|---|---|
| 可选来源 SCC 固定三个：`13`、`17`、`50` | `azzi600_01.4gl:181`–`azzi600_01.4gl:183`（`WHERE gzca001 IN ('13','17','50')`） |
| 下拉显示文字 = `gzca001||'. '||gzcal003`（分类码 + 说明，语言别 `g_lang`） | `azzi600_01.4gl:181`–`azzi600_01.4gl:182` |
| 待同步清单 = 该 SCC 在 `gzcb_t` 中的所有分类值 + `gzcbl_t.gzcbl004` 说明 | `azzi600_01.4gl:464`–`azzi600_01.4gl:467`（`LEFT JOIN ds.gzcbl_t … gzcbl003='<g_lang>'`） |
| 目标表 = `gzcc_t`（状态码设定），栏位语义：`gzcc001` 表编号 PK、`gzcc002` 状态码栏位、`gzcc003` 系统分类码、`gzcc004` 分类值 PK、`gzcc005` 客制否、`gzcc006` 显示顺序 | `azzi600_01.4gl:219`–`azzi600_01.4gl:232`（注释逐栏说明） |
| 写 `gzcc003 = 所选 SCC`、`gzcc004 = 所选分类值` | `azzi600_01.4gl:300`–`azzi600_01.4gl:301` |
| 只同步「有勾选」的值（`checkbox='Y'`） | `azzi600_01.4gl:293` |
| 只针对「已在该 SCC 下建有 `gzcc_t` 设定」的表（先 `SELECT DISTINCT gzcc001 FROM gzcc_t WHERE gzcc003 = ?` 收集表清单） | `azzi600_01.4gl:236`–`azzi600_01.4gl:259` |
| `gzcc002`（状态码栏位名）= 表编号去掉末 2 码 + `"stus"` | `azzi600_01.4gl:297`–`azzi600_01.4gl:299` |
| 新增或更新：先 `INSERT`，撞键（`SQLCA.sqlcode = -268`）则改 `UPDATE` | `azzi600_01.4gl:306`–`azzi600_01.4gl:318` |
| 更新前先锁 `gzcc_t`（`WHERE gzcc001=? AND gzcc004=? FOR UPDATE`） | `azzi600_01.4gl:198`–`azzi600_01.4gl:204`、`azzi600_01.4gl:351`–`azzi600_01.4gl:398` |
| 进度条与交易 | `azzi600_01.4gl:287`、`azzi600_01.4gl:290`、`azzi600_01.4gl:348`（`COMMIT WORK`） |

### 6.3 源/目标环境如何判断：**代码里没有环境判断**

| 事实 | 证据 |
|---|---|
| 全文无 `DGENV`/`TOPIND`/`g_enterprise` 判断（`azzi600_01.4gl` 内无这些标识） | `azzi600_01.4gl:29`–`azzi600_01.4gl:41`（仅 `IMPORT os` + `SCHEMA ds` + `GLOBALS top_global.inc`） |
| 唯一的连线动作是 `DISCONNECT CURRENT`，其后的「切到营运中心」`CONNECT` 仍是 `#todo` 注释 | `azzi600_01.4gl:88`–`azzi600_01.4gl:93` |
| 表名一律写死 `ds.`（`ds.gzca_t`、`ds.gzcal_t`、`ds.gzcb_t`、`ds.gzcbl_t`、`ds.gzcc_t`） | `azzi600_01.4gl:181`–`azzi600_01.4gl:183`、`azzi600_01.4gl:198`–`azzi600_01.4gl:199`、`azzi600_01.4gl:303`、`azzi600_01.4gl:314`、`azzi600_01.4gl:464`–`azzi600_01.4gl:466` |

即：来源与目标在**同一个连线**的 `ds` 资料库内（`gzcb_t`/`gzcbl_t` → `gzcc_t`），不涉及跨环境。

### 6.4 「同步后默认生效/失效」的实现

| 事实 | 证据 |
|---|---|
| 选项为 RadioGroup，`Item value="Y"` → `同步后默认生效`；`Item value="N"` → `同步后默认失效` | `azzi600_01.42f:formonly.ra_enable_disable`（`RadioGroup` → `Item [Y]` / `Item [N]`）；文案 `azzi600_01.42s:lbl_syn_enable`、`azzi600_01.42s:lbl_syn_disable` |
| 预设值 `g_enable_disable = "Y"` 并 `DISPLAY` 到 `ra_enable_disable` | `azzi600_01.4gl:189`–`azzi600_01.4gl:191` |
| 该值直接写入 `gzcc_t.gzccstus`（状态） | `azzi600_01.4gl:282`、`azzi600_01.4gl:307`、`azzi600_01.4gl:316` |
| 预设 SCC = `13`，预设清单 = SCC 13 的所有值 | `azzi600_01.4gl:188`、`azzi600_01.4gl:194` |
| 按钮：`btn_confirm` 开始同步（清单位非空才执行），`btn_cancel` 取消 | `azzi600_01.4gl:140`–`azzi600_01.4gl:148` |

---

## 7. 代码里如何消费 SCC

### 7.1 `cl_set_combo_scc(ps_field_name, ps_gzca001)` —— 下拉绑定机制

签名与全文（`cl_set_combo.4gl:90`–`cl_set_combo.4gl:167`）：

```text
cl_set_combo.4gl:90   PUBLIC FUNCTION cl_set_combo_scc(ps_field_name,ps_gzca001)
cl_set_combo.4gl:109     LET lt_token = base.StringTokenizer.create(ps_gzca001, "+")
cl_set_combo.4gl:115   SELECT gzca001 INTO pc_gzca001 FROM gzca_t
cl_set_combo.4gl:116    WHERE gzca001 = pc_gzca001 AND gzcastus = "Y"
cl_set_combo.4gl:119      DECLARE p_scc_item_cs CURSOR FOR
cl_set_combo.4gl:120       SELECT gzcb002, gzcbl004
cl_set_combo.4gl:121         FROM gzcb_t LEFT JOIN gzcbl_t ON gzcb002 = gzcbl002
cl_set_combo.4gl:122                                      AND gzcb001 = gzcbl001
cl_set_combo.4gl:123                                      AND gzcb001 = pc_gzca001
cl_set_combo.4gl:124                                      AND gzcbl003 = g_dlang
cl_set_combo.4gl:128         ORDER BY gzcb012
cl_set_combo.4gl:144            LET pa_array[li_cnt].value = pc_gzcb002 CLIPPED
cl_set_combo.4gl:146               LET pa_array[li_cnt].label_tag = pc_gzcb002 CLIPPED
cl_set_combo.4gl:148            LET pa_array[li_cnt].label = pc_gzcbl004 CLIPPED
cl_set_combo.4gl:161    CALL cl_set_combo_detail(ps_field_name, pa_array)
```

机制事实：

| 项 | 值 | 证据 |
|---|---|---|
| 读哪张表 | `gzcb_t` LEFT JOIN `gzcbl_t` | `cl_set_combo.4gl:120`–`cl_set_combo.4gl:124` |
| 语言别 | `gzcbl003 = g_dlang`（**资料语言别**，非介面语言别） | `cl_set_combo.4gl:124`；`top_global.inc:29` |
| 值列 / 说明列 | value=`gzcb002`，label=`gzcbl004`，label_tag=`gzcb002` | `cl_set_combo.4gl:144`–`cl_set_combo.4gl:148` |
| 排序 | `ORDER BY gzcb012`（即画面「选项顺序」） | `cl_set_combo.4gl:128` |
| 启用过滤 | 先查 `gzca_t.gzcastus='Y'`，停用的 SCC **不产生任何选项**（`pc_gzca001` 被清空） | `cl_set_combo.4gl:115`–`cl_set_combo.4gl:118` |
| 多 SCC 组合 | 支持 `'3084+20002'` 形式，逐个 SCC 追加选项 | `cl_set_combo.4gl:109`–`cl_set_combo.4gl:112`、`cl_set_combo.4gl:139`–`cl_set_combo.4gl:141` |
| 无绑定时 | 空数组（不报错） | `cl_set_combo.4gl:118`、`cl_set_combo.4gl:155` |

### 7.2 `cl_set_combo_scc_part(field, scc, token)` —— 只保留指定值

用于状态类 SCC（只允许数个值）。`cl_set_combo.4gl:472`–`cl_set_combo.4gl:548`：先按 `,` 切 token（`cl_set_combo.4gl:493`–`cl_set_combo.4gl:498`），查表同样走 `gzcb_t` + `gzcbl_t`（`cl_set_combo.4gl:506`–`cl_set_combo.4gl:515`），逐值比对 token，命中才加入选项（`cl_set_combo.4gl:528`–`cl_set_combo.4gl:541`）。

### 7.3 本程序里的实际调用（可直接复制）

```text
azzi600.4gl:376   CALL cl_set_combo_scc_part('gzcastus','17','N,Y')
azzi600.4gl:378   CALL cl_set_combo_scc('gzca004','4')
azzi600.4gl:379   CALL cl_set_combo_scc('gzcb015','200')
```

### 7.4 `cl_get_scc_desc` / `s_desc_gzcbl004_desc` 签名与返回

```text
cl_get.4gl:1368   PUBLIC FUNCTION cl_get_scc_desc(p_scc,p_scc_value)
cl_get.4gl:1369      DEFINE p_scc STRING,
cl_get.4gl:1370             p_scc_value STRING
cl_get.4gl:1373             l_gzcbl004 LIKE gzcbl_t.gzcbl004
cl_get.4gl:1380      LET ls_sql = "SELECT gzcbl004",
cl_get.4gl:1381                    " FROM gzcbl_t",
cl_get.4gl:1382                   " WHERE gzcbl001='",p_scc,"' AND gzcbl002='",p_scc_value,"' AND gzcbl003='",g_dlang,"'"
cl_get.4gl:1387       RETURN l_gzcbl004 CLIPPED
cl_get.4gl:1389       RETURN NULL
```

| 项 | 事实 | 证据 |
|---|---|---|
| `cl_get_scc_desc` 入参 | `p_scc`（分类码）、`p_scc_value`（分类值），两者 `trim()` | `cl_get.4gl:1369`–`cl_get.4gl:1377` |
| 返回 | `gzcbl_t.gzcbl004 CLIPPED`；异常时返回 `NULL` | `cl_get.4gl:1373`、`cl_get.4gl:1387`、`cl_get.4gl:1388`–`cl_get.4gl:1390` |
| 不查 `gzcb_t`（不验证值是否存在） | 纯查 `gzcbl_t` | `cl_get.4gl:1380`–`cl_get.4gl:1382` |

```text
s_desc.4gl:1014   PUBLIC FUNCTION s_desc_gzcbl004_desc(p_gzcb001,p_gzcb002)
s_desc.4gl:1015   DEFINE p_gzcb001  LIKE gzcb_t.gzcb001
s_desc.4gl:1016   DEFINE p_gzcb002  LIKE gzcb_t.gzcb002
s_desc.4gl:1017   DEFINE r_desc     LIKE gzcbl_t.gzcbl004
s_desc.4gl:1019      SELECT gzcbl004
s_desc.4gl:1021        FROM gzcb_t,gzcbl_t
s_desc.4gl:1022       WHERE gzcb001 = p_gzcb001 AND gzcb002 = p_gzcb002
s_desc.4gl:1023         AND gzcb001 = gzcbl001  AND gzcb002 = gzcbl002
s_desc.4gl:1024         AND gzcbl003 = g_dlang
```

| 项 | 事实 | 证据 |
|---|---|---|
| `s_desc_gzcbl004_desc` 入参 | `p_gzcb001`（SCC 码）、`p_gzcb002`（分类值） | `s_desc.4gl:1015`–`s_desc.4gl:1016` |
| 返回 | `r_desc LIKE gzcbl_t.gzcbl004`（说明） | `s_desc.4gl:1017`、`s_desc.4gl:1026` |
| 与 `cl_get_scc_desc` 差异 | 本例多 `gzcb_t` join（值必须存在才带得出说明），且 `WHENEVER ERROR CONTINUE`（不跳错） | `s_desc.4gl:1018`、`s_desc.4gl:1021`–`s_desc.4gl:1023` |

### 7.5 `LIKE gzcbl_t.gzcbl004` 这类字段定义的含义

- 它是「SCC 分类值说明」栏位的**型别来源**：要放「分类值说明」的变量/画面栏都声明成 `LIKE gzcbl_t.gzcbl004`，型别与长度直接继承该栏定义（画面端解析为 VARCHAR(500)）。
- 本程序内：画面栏 `gzcbl004/gzcbl005/gzcbl006` 与多语言暂存记录全部这样声明 — `azzi600.4gl:84`–`azzi600.4gl:86`、`azzi600.4gl:145`–`azzi600.4gl:147`。
- 业务程序的惯例：在业务表 SCC 值栏位 `xxxxNNN` 之外，再带一个 `<栏位>_gzcbl004` 的说明栏，型别取 `LIKE gzcbl_t.gzcbl004` — 例：`aapr110_k01.4gl:45`（`apbb003_gzcbl004 LIKE gzcbl_t.gzcbl004`）、`aapr110_k01.4gl:127`（`apba004_gzcbl004`）。
- 反例（说明栏型别改取 `gzcal_t.gzcal003`，即 SCC 主档说明而非分类值说明）：`azzi650.4gl:117` `gzad006_desc LIKE gzcal_t.gzcal003`。

---

## 8. 与其它素材的关系

### 8.1 消息码：`gzze_t` 的「信息类型」就是 SCC `106`

| 事实 | 证据 |
|---|---|
| 消息维护作业把 `gzze007` 绑到 SCC `106` | `azzi920.4gl:306` `CALL cl_set_combo_scc('gzze007','106')` |
| `gzze007` 的中文标签 = 信息类型（ComboBox，必填） | `azzi920` 的 42f/42s 解析结果（`tt interface fields`）：`bpage_1 / 信息类型 / gzze007 / ComboBox / VARCHAR(1) / 是`，标签键 `lbl_gzze007` |
| 该值被 `cl_err` 当作错误呈现型态使用 | `cl_err.4gl:123`（`lc_gzze007 LIKE gzze_t.gzze007, #訊息類別`）、`cl_err.4gl:585`（`SELECT … gzze007 … FROM gzze_t`）、`cl_err.4gl:657`（`LET g_errparam.type = lc_gzze.gzze007`） |

即：SCC `106` 的分类值集合就是消息「信息类型」的可选集合；`cl_err` 把它放进 `g_errparam.type`，由该值决定错误的呈现方式。

### 8.2 `azzi650`（应用分类维护）引用 SCC 的方式：**不走下拉，走开窗 + 存在性/启用检核**

| 事实 | 证据 |
|---|---|
| 栏位语义：`gzad006` = 系统分类码（ButtonEdit，SMALLINT），`gzad006_desc` = 系统分类码说明 | `azzi650.4gl:116`–`azzi650.4gl:117`；`azzi650.42f`/`azzi650.42s`（`page_3 / 系统分类码 / gzad006`、`page_3 / 系统分类码说明 / gzad006_desc`） |
| 开窗取 SCC，且只开启用中的：`g_qryparam.where = " gzcastus = 'Y' "` → `q_gzca001()` | `azzi650.4gl:9451`–`azzi650.4gl:9454` |
| 检核 1：`gzca_t` 必须存在该码（报 `azz-00023`） | `azzi650.4gl:17018`–`azzi650.4gl:17032` |
| 检核 2：该码必须启用（`gzcastus='Y'`，报 `sub-01302`，并指名 `azzi600` 为来源作业） | `azzi650.4gl:17033`–`azzi650.4gl:17037` |
| 错误讯息里的栏位名称是**运行时去 azzi600 的 42s 捞标签**：`s_azzi902_get_gzzd('azzi600',"lbl_gzca001")` | `azzi650.4gl:17024` |
| 说明回填：`gzcal_t.gzcal003`（语言别 `g_dlang`） | `azzi650.4gl:16163`–`azzi650.4gl:16172` |
| 与 SCC 值无关的另一条路：`gzad005`（参考型态）为 `1` 时对 SCC，为其它值时对 ACC（`gzaa_t`/`gzaal_t`） | `azzi650.4gl:17018`（`p_gzaj005 = '1'` 分支）、`azzi650.4gl:17039`（`p_gzaj005 = '4'` 分支）、`azzi650.4gl:16166`–`azzi650.4gl:16169` |

### 8.3 SCC 值的扩展字段（`gzcb003`..`gzcb011`）如何被业务引用

本程序内有代码消费的分类值扩展/旗标栏共 5 个（`gzcb004`、`gzcb005`、`gzcb012`、`gzcb013`、`gzcb015`），其中落在 `gzcb003`..`gzcb011` 区间的只有 `gzcb004`/`gzcb005`：

| 栏位 | 本程序内的消费方式 | 证据 |
|---|---|---|
| `gzcb004` | 当 action id，去 `gzzq_t` 换多语言动词，写进画面「系统应用字段三」`gzcb005` | `azzi600.4gl:4455`、`azzi600.4gl:6561`、`azzi600.4gl:8153`–`azzi600.4gl:8157` |
| `gzcb005` | 承接上面换出来的 action 动词说明（显示用） | `azzi600.4gl:4455`、`azzi600.4gl:6561` |
| `gzcb012` | 下拉选项排序键 | `cl_set_combo.4gl:128`、`cl_set_combo.4gl:515`；带号 `azzi600.4gl:4542` |
| `gzcb013` | 标准/客制旗标（`s`/`c`） | `azzi600.4gl:4510`、`azzi600.4gl:4539`–`azzi600.4gl:4541`、`azzi600.4gl:4683`、`azzi600.4gl:4693`、`azzi600.4gl:8262` |
| `gzcb015` | 库存异动分类，仅 SCC `24` 时显示，选项来自 SCC `200` | `azzi600.4gl:3102`–`azzi600.4gl:3106`、`azzi600.4gl:379` |
| `gzcb003`/`gzcb006`..`gzcb011` | 本程序仅存储与显示，无逻辑消费（`azzi600.4gl` 内无其它引用） | `azzi600.4gl:6716`、`azzi600.4gl:6809`（仅出现在 INSERT/UPDATE 栏位清单） |

业务程序侧的实际引用形态（以 `gzcb001`=SCC 码 + `gzcb002`=业务栏位定位收值，再用扩展栏做分类/开关）：

```text
aapi011.4gl:5362  LET g_sql = g_sql," AND glab003 IN (SELECT gzcb002 FROM gzcb_t WHERE gzcb001 = '8504' AND gzcb003 = '1') "
aapp141.4gl:3461  LET l_sql = "SELECT gzcb002 FROM gzcb_t WHERE gzcb001 = '2060' AND gzcb003 = 'Y'"
aapp330.4gl:2657  DECLARE sel_gzcb002 CURSOR FOR SELECT gzcb002 FROM gzcb_t WHERE gzcb001='8502' AND gzcb007="Y"
aapq130.4gl:5636  SUM((CASE WHEN (SELECT gzcb004 FROM gzcb_t WHERE gzcb001 = '8522' AND gzcb002 = (SELECT apbb003 FROM apbb_t WHERE apbbent = apcaent AND apbbdocno = apca018)) = 'N' THEN 0 ELSE apcb007 END)) pmdt0562,
aapq110.4gl:1738  … apba004||'.'||(SELECT gzcbl004 FROM gzcb_t,gzcbl_t WHERE gzcb001 = '8541' AND gzcb002 = apba004 AND gzcb001 = gzcbl001  AND gzcb002 = gzcbl002 AND gzcbl003 = '",g_dlang,"') ,
```

上述用例中：`gzcb003` 当分类/分组旗标、`gzcb004` 当代码型扩展值、`gzcb007` 当 Y/N 开关、`gzcbl004` 当说明文字（固定按 `g_dlang`）；各 SCC 的扩展栏语义由该 SCC 自己的规格决定（见第 10 节第 10 条）。

---

## 9. 易错点（每条附证据）

1. **编号区间有两套口径**：画面文字（`lbl_str1`~`lbl_str3`）是一套，代码实际读的是 SCC `4` 的 `gzcb004/gzcb005`（另一套）。且 `lbl_str1`~`lbl_str3` 覆盖到 `50000`，但**没有 10001~16000 这一段**；真正的全域硬边界是 1~50000。
   - `azzi600.42s:lbl_str1`、`azzi600.42s:lbl_str3`（`16001~18000` 前一段止于 `10000`）
   - `azzi600.4gl:3876`（1~50000 硬校验）
   - `azzi600.4gl:8224`–`azzi600.4gl:8226`（模块区间改读 SCC `4`）
   - `azzi600.4gl:8004`–`azzi600.4gl:8133`（旧硬编码区间整段注释）

2. **客制前缀/客制环境限制是「双向」的**：标准环境不能建 User 自定（模块 7）与行业别（模块 8）；客制环境只能建模块 7；两边的错误码不同（`azz-00251` / `azz-00750` / `azz-11138`）。
   - `azzi600.4gl:3819`–`azzi600.4gl:3827`（标准环境禁 7）
   - `azzi600.4gl:3828`–`azzi600.4gl:3836`（客制环境只允许 7）
   - `azzi600.4gl:3838`–`azzi600.4gl:3847`（标准环境禁 8）
   - 新增预设：`azzi600.4gl:3183`–`azzi600.4gl:3188`（客制环境预设 `gzca004='7'`、`gzca002='N'`）

3. **语言别有两份记录，且写的是「资料语言别」**：介面语言别 `g_lang`（`gzzy001`）与资料语言别 `g_dlang`（`gzzy003`）不同；清单说明取 `g_lang`，多语言表读写一律 `g_dlang`。同一 SCC 在不同资料语言别下是不同的 `gzcal_t`/`gzcbl_t` 行，只改一边不会同步另一边。
   - `top_global.inc:28`–`top_global.inc:29`
   - 清单用 `g_lang`：`azzi600.4gl:1399`、`azzi600.4gl:1408`、`azzi600.4gl:6516`
   - 多语言写用 `g_dlang`：`azzi600.4gl:4165`、`azzi600.4gl:4653`、`azzi600.4gl:5440`、`azzi600.4gl:6116`

4. **「使用中不可删」只在单头删除时拦，删单个分类值不拦**：单头删除前跑 `azzi600_scc_use_chk('d',gzca001,'')`（grep 源码）；而单身删除里同一条检查已被注释掉。
   - `azzi600.4gl:6246`（单头删除前检查）
   - `azzi600.4gl:4719`–`azzi600.4gl:4721`（单身删除的同类检查**已 mark**）
   - `azzi600.4gl:8304`–`azzi600.4gl:8307`（实现方式：`grep "cl_set_combo_scc(" $ERP/???/4gl/*.4gl | grep "'<SCC>')"`）
   - `azzi600.4gl:8355`（删除时错误码 `azz-00601`）、`azzi600.4gl:8357`（查询使用时 `azz-00603`）、`azzi600.4gl:8409`（无任何程式使用 `sub-01506`）

5. **同步会覆盖既有状态码设定**：`gzcc_t` 以 `gzcc001+gzcc004` 为主键，撞键即 `UPDATE`（把 `gzccstus` 改成所选「生效/失效」），不是插入新行。
   - `azzi600_01.4gl:270`–`azzi600_01.4gl:275`（UPDATE 语句定义）
   - `azzi600_01.4gl:310`–`azzi600_01.4gl:318`（`-268` 分支）
   - `azzi600_01.4gl:282`（状态来源 = 画面选项）

6. **标准环境不可改/删标准码（单头与单身两套错误码）**：
   - 客制环境删除「系统标准 = Y」的单头：`azz-00050` — `azzi600.4gl:6255`–`azzi600.4gl:6265`
   - 客制环境删除 `gzcb013='s'` 的分类值：`azz-00051` — `azzi600.4gl:4683`–`azzi600.4gl:4691`
   - 标准环境删除 `gzcb013='c'` 的分类值：`azz-00750` — `azzi600.4gl:4693`–`azzi600.4gl:4701`
   - 客制环境修改标准分类值（点「update_item」带值）：`azz-00049` — `azzi600.4gl:8262`–`azzi600.4gl:8270`，调用点 `azzi600.4gl:4315`
   - 单头新增时标准环境不可选模块 7 / 8、客制环境不可选非 7 — 见第 2 条

7. **`gzcb013` 的预设值会被客制环境强制改写**：画面预设写 `'s'`，但客制环境在 `BEFORE INSERT` 里强制改成 `'c'`；复制整张单时也强制改 `'c'`。
   - `azzi600.4gl:4510`（预设 `s`）
   - `azzi600.4gl:4539`–`azzi600.4gl:4541`（客制环境强制 `c`）
   - `azzi600.4gl:6049`–`azzi600.4gl:6052`（复制时改 `c`）

8. **停用的 SCC 会在下拉里整体消失**（不是灰显），因为 `cl_set_combo_scc` 先过 `gzcastus='Y'`，取不到就把 `pc_gzca001` 清空、直接不产生选项。
   - `cl_set_combo.4gl:115`–`cl_set_combo.4gl:118`
   - 停用/启用由 `statechange` 改 `gzcastus`：`azzi600.4gl:7492`–`azzi600.4gl:7507`、`azzi600.4gl:7535`–`azzi600.4gl:7538`

9. **「选项顺序」`gzcb012` 是唯一键兼排序键**：新增时自动取 `MAX+10`（格式 `"&&&&"`），手改时若与同 SCC 其它值重复会被退回。
   - `azzi600.4gl:4542`–`azzi600.4gl:4546`
   - `azzi600.4gl:4958`–`azzi600.4gl:4967`
   - 排序消费：`cl_set_combo.4gl:128`、`azzi600.4gl:6525`

10. **`gzcbl_t` 的 INSERT 只写 5 个栏位**（`gzcb001,gzcb002,gzcbl003,gzcbl004,gzcbl005`），`gzcbl006`（应用说明）只经 `cl_multitable` 写入；`cl_multitable` 失败会 `CANCEL INSERT`，但紧随其后的 `INSERT INTO gzcbl_t` 之后没有单独的 `SQLCA` 判断，直接进了 `s_transaction_end('Y','0')`。
    - `azzi600.4gl:4653`
    - `azzi600.4gl:4637`、`azzi600.4gl:4646`–`azzi600.4gl:4650`
    - `azzi600.4gl:4655`（`s_transaction_end('Y','0')`）

11. **`gzcb015` 只在 SCC 码等于 `24` 时显示**，其它 SCC 一律隐藏，不要以为它每张单都能维护。
    - `azzi600.4gl:3102`–`azzi600.4gl:3106`

12. **`azzi600_action_chk()` 在本环境是空壳（恒 TRUE）**：想加「不可修改」之类的闸门，必须自己在 add-point 写。
    - `azzi600.4gl:7855`–`azzi600.4gl:7859`
    - 调用点：`azzi600.4gl:3408`（修改）、`azzi600.4gl:6232`（删除）、`azzi600.4gl:7438`（状态切换）

---

## 10. 未解 / 待确认

1. **`gzzq_t` 是否等于任务所说的「使用中」表——与源码不符。** 源码里 `gzzq_t` 只用于 ACTION 动词多语言说明（`azzi600.4gl:8147`–`azzi600.4gl:8159`），「使用中」由 grep 源码实现（`azzi600.4gl:8287`–`azzi600.4gl:8417`）。任务描述里的「gzzq_t（使用中）」术语出处待确认。

2. **`azzi600_01` 是否原本设计为跨环境同步。** 代码内无任何环境判断（`azzi600_01.4gl:29`–`azzi600_01.4gl:41`），`DISCONNECT CURRENT` 之后的「切到营运中心」仍是 `#todo`（`azzi600_01.4gl:88`–`azzi600_01.4gl:93`）。实际运行连线到哪个资料库，需在环境上验证。

3. **同步功能的存在性与头注释矛盾。** 头注释写「把狀態碼資料同步功能拿掉」（`azzi600.4gl:19`，单号 160615-00035），但 `ON ACTION syn_status` 仍调用 `azzi600_01_synchro_status()`（`azzi600.4gl:1175`–`azzi600.4gl:1183`）。是本环境客制加回还是标准版本已恢复，待确认。

4. **`cl_ap_chk_range` 的实现与参数语义未取得。** 只读到调用点（`azzi600.4gl:3876`），可用只读素材中未见该函数定义（`com/lib/4gl`、`com/sub/4gl` 均无命中）。

5. **SCC `4` 的实际区间值未查库。** 模块与编号上/下界的最终依据是 `gzcb_t WHERE gzcb001='4'` 的 `gzcb004/gzcb005`（`azzi600.4gl:7964`、`azzi600.4gl:8224`），实际值需查数据；`lbl_str1`~`lbl_str3` 的文案与注释掉的 CASE（`azzi600.4gl:8184`–`azzi600.4gl:8209`）是另外两套口径。

6. **SCC `106` 的取值清单未查。** 只确认 `gzze007`（信息类型）绑定 SCC `106`（`azzi920.4gl:306`）且被 `cl_err` 当作 `g_errparam.type`（`cl_err.4gl:657`）；具体有哪些类型值、各自呈现行为，需查 SCC 106 数据与 `cl_err` 后续分支。

7. **`lbl_str4`/`lbl_str5`（数值形态 1~100 / `c_` 前缀）的执法者不在本程序。** `azzi600.4gl` 全文无 `c_` 字面量、无按值大小的判断（仅第 4.4 节所列证据）。这两条规则是否由其它程序或资料库约束执行，待确认。

8. **「数值形态/文本形态」针对的是分类码还是分类值，按画面几何推断为分类值**（`lbl_str7` 与 `lbl_str4` 同为 posY=3、`lbl_str4/5` 在 posX=56，见 4.1 表），但 `gzca001` 本身是 INTEGER（无法存 `c_` 前缀）。原厂文件对此的正式定义待确认。

9. **`azzi600_syn.42f` 这份窗体（3302 bytes）属于哪一个程序**：本次只读素材中未出现引用它的 4GL，未展开。

10. **本程序未处理的口径**：SCC 值的 `gzcb003`/`gzcb006`..`gzcb011` 语义（各 SCC 分别代表什么），程序内无注释、无消费点（见 8.3），需查各 SCC 的规格或消费端程序。
