> **状态：调研原始记录（未逐条复核）** —— 2026-12-11 由子代理从镜像源码提取，行数/行号/环境归属可能有偏差；正式结论以 01–06 与 FILE-INDEX 为准。azzi600/azzi650 的部分 `com/**` 行号取自 `<对照环境>` 镜像（环境代号仅为匿名称呼）。

# azzi650 应用分类维护作业（ACC）事实清单

> 只做事实提取。每条事实后附 `文件:行号`。中文标签与 42s 逐字一致（简体）。
> 源码环境：`<测试环境>` 镜像；`com/**` 公共库在 `<测试环境>` 镜像中不存在，取自 `<对照环境>` 镜像（见第 10 节）。

---

## 1. 元信息

| 项 | 值 | 依据 |
|---|---|---|
| 主程序 | `erp/azz/4gl/azzi650.4gl`，17056 行（非空行 16862） | 文件实测 |
| 子程序 | `erp/azz/4gl/azzi650_01.4gl`，2736 行 | 文件实测 |
| 语言档 | `erp/azz/42s/zh_CN/azzi650.42s`（4718 字节）、`azzi650_01.42s`（196 字节） | 文件实测 |
| 画面档 | `erp/azz/42f/azzi650.42f`（78837 字节）、`azzi650_01.42f`（4073 字节） | 文件实测 |
| 用途一句话 | 應用分類碼維護作業（ACC）：维护应用分类单头、20 个参考字段的画面设置与控制设置；作业注册不在本程序内完成，而是带参数呼叫 `azzi910` 完成 | `azzi650.4gl:9`、`:16394`、`:16421` |
| 程式性质 | 未解开 Section、非 freestyle；a00 样板 Version:3 | `azzi650.4gl:1`、`:2`、`:4` |
| 标准版次 / PR 版次 | SD 0015 (2022-09-30 10:54:41)、PR 0015 (2023-06-17 14:45:44) | `azzi650.4gl:5` |
| 客制版次 | SD 0000、PR 0000（未客制） | `azzi650.4gl:6` |
| Build | 001183 | `azzi650.4gl:7` |
| Creator / Modifier | `<工号>` (2013-06-01 00:00:00) / `<工号>` -SD/PR- `<工号>` | `azzi650.4gl:10`、`:11` |
| 子程序用途 | 應用分類碼開窗（oocq_t 值的维护与多选带值） | `azzi650_01.4gl:9` |
| 子程序版次 | SD 0001 (2014-05-23 16:27:56)，Build 000672，Creator `<工号>` | `azzi650_01.4gl:5`、`:7`、`:10` |

### 头部变更记录（原文摘要，共 5 条）

| 行 | 原文 |
|---|---|
| `azzi650.4gl:18` | `#160318-00005#55  2016/03/31  <人员>   修正azzi902重复定义之错误讯息` |
| `azzi650.4gl:19` | `#170330-00061#1   2017/03/30  BY <人员>  已存在的ACC會有gzad_t/gzaj_t資料缺失的問題，判斷若gzad_t/gzaj_t沒資料則自動補上` |
| `azzi650.4gl:20` | `#190401-00028#1   2019/04/02  by <工号>  行业别命名规则调整:按照gzcl_t设定的范围进行带值、检核` |
| `azzi650.4gl:21` | `#200406-00010#27  2022/09/30  by <工号>  隱藏助記碼欄位` |
| `azzi650.4gl:22` | `#230616-00017#1  2023/06/17  By <工号>  修正來源說明表檢核是否為多語言表時，KEY值判斷要增加判斷4位KEY值` |

注：第 20 行的变更记录原文写「按照 `gzcl_t` 设定的范围」，但程式实际查询的是 `gzcm_t`（`SELECT gzcm004,gzcm005 FROM gzcm_t`，`azzi650.4gl:16044`–`:16046`）。注释与程式码表名不一致，属原文事实。

---

## 2. 入口与画面

### 2.1 入口 / 程序号 / 菜单

| 项 | 值 | 依据 |
|---|---|---|
| 程序号 | `azzi650` | `azzi650.4gl:8` |
| 子程序号 | `azzi650_01` | `azzi650_01.4gl:8` |
| 主程序类型 | 主程式類型（`MAIN`） | `azzi650.4gl:330`–`:331` |
| 子程序类型 | 子程式類型（`PUBLIC FUNCTION azzi650_01(--)`） | `azzi650_01.4gl:132`–`:133` |
| 作业编号（本作业自身注册） | `gzzz001='azzi650'`、`gzzz002='azzi650'`、`gzzz004=''`、`gzzzstus='Y'`（`<测试环境>@<ENT>` 实查 1 笔） | 运行库实查 |
| 界面窗口 | `OPEN WINDOW` 由 `cl_ap_formpath("azz","azzi650")` 决定 | `azzi650_01.4gl:171` |

### 2.2 设计器侧入口（设计器菜单，非 ERP 菜单）

| 项 | 值 | 依据 |
|---|---|---|
| 多语言键 | `menu_azzi650` | `zh-cn.xaml:79` |
| 简中原文 | `应用分类维护作业（azzi650）` | `zh-cn.xaml:79` |
| 繁中 | `應用分類維護作業（azzi650）` | `zh-tw.xaml:79` |
| 英文 | `Maintain Application Category Codes (ACC)（azzi650）` | `en-us.xaml:80` |
| 菜单项挂载 | `Header="{StaticResource menu_azzi650}" Command="cmds:MenuCommands.azzi650Command"` | `SpecDesignerMainWindow.xaml:450`–`:451` |
| 显示条件 | 绑定 `PreferenceManager.Current.Settings.StandardView` → `BoolToVisibilityConverter`（仅标准视图显示） | `SpecDesignerMainWindow.xaml:452` |
| 命令定义 | `MenuCommands.azzi650Command` = `new RoutedCommand("azzi650Command", typeof(MenuCommands))` | `MenuCommands.cs:1504`–`:1513` |
| 可执行判定 | `CanExecuteazzi650` → `e.CanExecute = true` | `MenuCommands.cs:1517`–`:1519` |
| 执行动作 | `Executedazzi650` → `ConnectionManager.RunProgram("azzi650")` | `MenuCommands.cs:1523`–`:1525` |

### 2.3 页面结构（42f）

| 容器 | Page id | 标签 text 键 | 标签原文 |
|---|---|---|---|
| Folder `master` (`azzi650.42f:130`) | `master_folder_page` | `page_1` | 基本数据 |
| Folder `master` | `master_folder_page_info` | `page_info` | 异动资讯 |
| Folder `detail` (`azzi650.42f:322`) | `bpage_1` | `bpage_1` | 参考字段画面设置 |
| Folder `detail` | `page_3` | `bpage_2` | 参考字段控制设置 |
| Folder `detail` | `page_4` | `azzi650.page_4` | 客制参考字段画面设置 |
| Folder `detail` | `page_5` | `azzi650.page_5` | 客制参考字段控制设置 |

依据：`azzi650.42f:130`、`:131`、`:229`、`:322`、`:323`、`:466`、`:606`、`:738`；标签原文 `azzi650.42s`（`page_1`/`page_info`/`bpage_1`/`bpage_2`/`azzi650.page_4`/`azzi650.page_5` 各条目）。

注：`page_3` 的标签 text 键是 `bpage_2`（不是 `page_3`），`azzi650.42f:466`。

### 2.4 页签 → 控件 → 中文标签 → 字段

#### 页签 1：基本数据（`master_folder_page`）

| 控件 | 中文标签（42s 键） | 字段 | 控件型态 | 依据 |
|---|---|---|---|---|
| 模块 | 模块（`lbl_gzaa004`） | `gzaa004` | ComboBox（SCC 18） | `azzi650.4gl:504` |
| 应用分类 | 应用分类（`lbl_gzaa001`） | `gzaa001` | ButtonEdit | `azzi650.42f` FormField `gzaa_t.gzaa001` |
| 说明 | 说明（`lbl_gzaal003`） | `gzaal003` | ButtonEdit（action=`update_item`，多语言） | `azzi650.4gl:6507`–`:6528` |
| 助记码 | 助记码（`lbl_glaal004`，键名是 gla 不是 gza） | `gzaal004` | ButtonEdit，`hidden="1"` | `azzi650.42f:170`、`:173` |
| 作业编号 | 作业编号（`lbl_gzzz001`） | `gzzz001`（派生，非 gzaa 栏位） | Edit | `azzi650.4gl:12499`–`:12503` |
| 系统标准 | 系统标准（`lbl_gzaa002`） | `gzaa002` | CheckBox（Y/N） | `azzi650.42f` |
| 允许录入多阶层结构 | 允许录入多阶层结构（`lbl_gzaa003`） | `gzaa003` | CheckBox（Y/N） | `azzi650.42f` |
| 开启时一并显示单身数据 | 开启时一并显示单身数据（`lbl_gzaa005`） | `gzaa005` | CheckBox（Y/N） | `azzi650.42f:198` |
| 作业名称 | 作业名称（`b_gzzz001_desc`；42s 另有 `lbl_gzzal003`=程序名称） | `gzzal003`（派生，来自 `gzzal_t`） | Edit | `azzi650.4gl:12504`–`:12507` |
| 状态码 | 状态码（`lbl_gzaastus`） | `gzaastus` | ComboBox（SCC 17，仅 N,Y） | `azzi650.4gl:472`、`azzi650.42f:221`–`:223` |
| 静态说明 | 应用分类范围说明：（`lbl_str_3`） | — | Label | `azzi650.42f:143` |
| 静态说明 | 集团/研发/销进存：1~999，制造：1000~1999，流通：2000~2999，财务：3000~3999（`lbl_str_1`） | — | Label | `azzi650.42f:146` |
| 静态说明 | 其它小模块：8000~8999，客制：9000~9999，行业别：10000~30000（`lbl_str_2`） | — | Label | `azzi650.42f:158` |

`gzaastus` 的 42s 键存在（`lbl_gzaastus`=状态码），但 42f 的 `gzaa_t.gzaastus` FormField 未绑定 `text`，编译器判为 `label-not-associated`（`azzi650.42f:221`）。

#### 页签 2：异动资讯（`master_folder_page_info`，`action="controlm"`）

Group `group_belong`（资料归属）：

| 控件 | 中文标签（42s 键） | 字段 | 控件型态 | 依据 |
|---|---|---|---|---|
| 资料所有者 | 资料所有者（`lbl_ownid`） | `gzaaownid` | ButtonEdit | `azzi650.42f:233`、`:238` |
| 资料所有部门 | 资料所有部门（`lbl_owndp`） | `gzaaowndp` | ButtonEdit | `azzi650.42f:249` |
| 资料录入者 | 资料录入者（`lbl_crtid`） | `gzaacrtid` | ButtonEdit | `azzi650.42f:260` |
| 资料录入部门 | 资料录入部门（`lbl_crtdp`） | `gzaacrtdp` | ButtonEdit | `azzi650.42f:271` |
| 资料录入日期 | 资料录入日期（`lbl_crtdt`） | `gzaacrtdt` | DateTimeEdit | `azzi650.42f:282` |

Group `group_stateinfo`（text 键 `group_state`=资料异动）：

| 控件 | 中文标签（42s 键） | 字段 | 控件型态 | 依据 |
|---|---|---|---|---|
| 最近更改者 | 最近更改者（`lbl_modid`） | `gzaamodid` | ButtonEdit | `azzi650.42f:291`、`:297` |
| 最近更改日期 | 最近更改日期（`lbl_moddt`） | `gzaamoddt` | DateTimeEdit | `azzi650.42f:308` |

以上 7 个字段的 42s 标签在 42f 中是独立 `Label` 元素，不与输入控件绑定（编译器报 `label-not-associated`）。

#### 页签 3：参考字段画面设置（`bpage_1`，`INPUT ARRAY g_gzac_d FROM s_detail1.*`）

一行 = 一个语言别（`gzac_t` 的一笔）。

| 控件 | 中文标签（42s 键，逐字） | 字段 | 控件型态 |
|---|---|---|---|
| 语言别 | 语言别（`lbl_gzac002`） | `gzac002` | ComboBox（`gzzy_t` 语系） |
| 应用分类码 | 应用分类码（`lbl_gzac023`） | `gzac023` | TextEdit |
| 上层应用分类码 | 上层应用分类码（`lbl_gzac024`） | `gzac024` | TextEdit |
| 参考字段一 | 参考字段一ButtonEdit（`lbl_gzac003`） | `gzac003` | TextEdit（显示用，标签内嵌控件种类） |
| 参考字段二 | 参考字段二ButtonEdit（`lbl_gzac004`） | `gzac004` | TextEdit |
| 参考字段三 | 参考字段三ButtonEdit（`lbl_gzac005`） | `gzac005` | TextEdit |
| 参考字段四 | 参考字段四ButtonEdit（`lbl_gzac006`） | `gzac006` | TextEdit |
| 参考字段五 | 参考字段五ButtonEdit（`lbl_gzac007`） | `gzac007` | TextEdit |
| 参考字段六 | 参考字段六Edit（`lbl_gzac008`） | `gzac008` | TextEdit |
| 参考字段七 | 参考字段七Edit（`lbl_gzac009`） | `gzac009` | TextEdit |
| 参考字段八 | 参考字段八Edit（`lbl_gzac010`） | `gzac010` | TextEdit |
| 参考字段九 | 参考字段九Edit（`lbl_gzac011`） | `gzac011` | TextEdit |
| 参考字段十 | 参考字段十Edit（`lbl_gzac012`） | `gzac012` | TextEdit |
| 参考字段十一 | 参考字段十一CheckBox（`lbl_gzac013`） | `gzac013` | TextEdit |
| 参考字段十二 | 参考字段十二CheckBox（`lbl_gzac014`） | `gzac014` | TextEdit |
| 参考字段十三 | 参考字段十三CheckBox（`lbl_gzac015`） | `gzac015` | TextEdit |
| 参考字段十四 | 参考字段十四CheckBox（`lbl_gzac016`） | `gzac016` | TextEdit |
| 参考字段十五 | 参考字段十五CheckBox（`lbl_gzac017`） | `gzac017` | TextEdit |
| 参考字段十六 | 参考字段十六ComboBox（`lbl_gzac018`） | `gzac018` | TextEdit |
| 参考字段十七 | 参考字段十七ComboBox（`lbl_gzac019`） | `gzac019` | TextEdit |
| 参考字段十八 | 参考字段十八ComboBox（`lbl_gzac020`） | `gzac020` | TextEdit |
| 参考字段十九 | 参考字段十九DateEdit（`lbl_gzac021`） | `gzac021` | TextEdit |
| 参考字段二十 | 参考字段二十DateEdit（`lbl_gzac022`） | `gzac022` | TextEdit |

依据：标签原文 `azzi650.42s`（`lbl_gzac002`~`lbl_gzac024`）；表格定义 `azzi650.42f:323`–`:465`；数组 `azzi650.4gl:7082`。

#### 页签 4：参考字段控制设置（`page_3`，标签 text 键 `bpage_2`，`INPUT ARRAY g_gzac2_d FROM s_detail2.*`）

固定 20 行，`gzad002` = 1..20（`azzi650.4gl:16349`–`:16351`）。

| 控件 | 中文标签（42s 键，逐字） | 字段 | 控件型态 |
|---|---|---|---|
| 参考字段编号 | 参考字段编号（`lbl_gzad002`） | `gzad002` | Edit |
| 参考字段 | 参考字段（`lbl_gzcbl004`） | `gzad002_desc`（formonly） | Edit |
| 画面元件种类 | 画面元件种类（`lbl_ref_style`） | `l_ref_style`（formonly，`noEntry=1`） | ComboBox |
| 显示否 | 显示否（`lbl_gzad003`） | `gzad003` | CheckBox（Y/N） |
| 可空白否 | 可空白否（`lbl_gzad004`） | `gzad004` | CheckBox（Y/N） |
| 数据源 | 数据源（`lbl_gzad005`） | `gzad005` | ComboBox（SCC 33） |
| 系统分类码 | 系统分类码（`lbl_gzad006`） | `gzad006` | ButtonEdit |
| 系统分类码说明 | 系统分类码说明（`lbl_gzad006_desc`） | `gzad006_desc`（formonly） | Edit |
| 建档开窗 | 建档开窗（`lbl_gzad007`） | `gzad007` | ButtonEdit |
| 校验带值 | 校验带值（`lbl_gzad008`） | `gzad008` | ButtonEdit |
| 说明来源表 | 说明来源表（`lbl_gzad015`） | `gzad015` | ButtonEdit |
| 说明字段编号 | 说明字段编号（`lbl_gzad016`） | `gzad016` | ButtonEdit |
| 说明来源表Key字段 | 说明来源表Key字段（`lbl_gzad017`） | `gzad017` | ButtonEdit |
| 形态 | 形态（`lbl_gzad009`） | `gzad009` | ComboBox（SCC 34） |
| 默认值 | 默认值（`lbl_gzad014`） | `gzad014` | Edit |
| 比较符号（最小值） | 比较符号（最小值）（`lbl_gzad010`，全角括号） | `gzad010` | ComboBox（SCC 35：`>,>=`） |
| 最小值 | 最小值（`lbl_gzad011`） | `gzad011` | Edit（DECIMAL 15,3） |
| 比较符号（最大值） | 比较符号（最大值）（`lbl_gzad012`，全角括号） | `gzad012` | ComboBox（SCC 35：`<,<=`） |
| 最大值 | 最大值（`lbl_gzad013`） | `gzad013` | Edit（DECIMAL 15,3） |

依据：`azzi650.42s`（`lbl_gzad002`~`lbl_gzad017`、`lbl_ref_style`、`lbl_gzcbl004`）；SCC 设置 `azzi650.4gl:675`–`:678`；`noEntry=1` 见 `azzi650.42f:481`。

#### 页签 5：客制参考字段画面设置（`page_4`，`INPUT ARRAY g_gzac3_d FROM s_detail3.*`）

| 控件 | 中文标签（42s 键，逐字） | 字段 |
|---|---|---|
| 语言别 | 语言别（`lbl_gzai002`） | `gzai002`（ComboBox） |
| 客制参考字段一~二十 | 参考字段一ButtonEdit … 参考字段二十DateEdit（`lbl_gzai003`~`lbl_gzai022`，后缀分布同 `gzac003..022`） | `gzai003`~`gzai022` |

依据：`azzi650.42s`（`lbl_gzai002`~`lbl_gzai022`）；数组 `azzi650.4gl:9731`。

#### 页签 6：客制参考字段控制设置（`page_5`，`INPUT ARRAY g_gzac4_d FROM s_detail4.*`）

| 控件 | 中文标签（42s 键，逐字） | 字段 |
|---|---|---|
| 客制参考字段编号 | 客制参考字段编号（`lbl_gzaj002`） | `gzaj002`（Edit） |
| 参考字段 | 参考字段（`lbl_gzcbl004`） | `gzaj002_desc`（formonly） |
| 画面元件种类 | 画面元件种类（`lbl_ref_style`） | `l_cref_style`（formonly，`noEntry=1`） |
| 显示否 | 显示否（`lbl_gzaj003`） | `gzaj003`（CheckBox Y/N） |
| 可空白否 | 可空白否（`lbl_gzaj004`） | `gzaj004`（CheckBox Y/N） |
| 数据源 | 数据源（`lbl_gzaj005`） | `gzaj005`（ComboBox SCC 33） |
| 系统分类码 | 系统分类码（`lbl_gzaj006`） | `gzaj006`（ButtonEdit） |
| 说明 | 说明（`lbl_gzcal003`） | `gzaj006_desc`（formonly） |
| 建档开窗 | 建档开窗（`lbl_gzaj007`） | `gzaj007`（ButtonEdit） |
| 校验带值 | 校验带值（`lbl_gzaj008`） | `gzaj008`（ButtonEdit） |
| 说明来源表 | 说明来源表（`lbl_gzaj015`） | `gzaj015`（ButtonEdit） |
| 说明字段编号 | 说明字段编号（`lbl_gzaj016`） | `gzaj016`（ButtonEdit） |
| 说明来源表Key字段 | 说明来源表Key字段（`lbl_gzaj017`） | `gzaj017`（ButtonEdit） |
| 型态 | 型态（`lbl_gzaj009`） | `gzaj009`（ComboBox SCC 34） |
| 默认值 | 默认值（`lbl_gzaj014`） | `gzaj014`（Edit） |
| 比较符号(最小值) | 比较符号(最小值)（`lbl_gzaj010`，半角括号） | `gzaj010`（ComboBox SCC 35 `>,>=`） |
| 最小值 | 最小值（`lbl_gzaj011`） | `gzaj011`（Edit） |
| 比较符号(最大值) | 比较符号(最大值)（`lbl_gzaj012`，半角括号） | `gzaj012`（ComboBox SCC 35 `<,<=`） |
| 最大值 | 最大值（`lbl_gzaj013`） | `gzaj013`（Edit） |

客制页签与标准页签的三处逐字差异：`型态`（gzaj009）vs `形态`（gzad009）；`比较符号(最小值)`（半角）vs `比较符号（最小值）`（全角）；`说明`（`lbl_gzcal003`，gzaj006_desc）vs `系统分类码说明`（`lbl_gzad006_desc`，gzad006_desc）。依据 `azzi650.42s`。

---

## 3. 数据模型（重点）

### 3.1 表清单与用途

| 表 | 说明（字典） | 本程序角色 | 依据 |
|---|---|---|---|
| `gzaa_t` | 应用分类档(ACC) | 单头 | `azzi650.4gl:58`–`:81` |
| `gzaal_t` | 应用分类多语言档 | 单头多语言（说明/助记码） | `azzi650.4gl:61`–`:62` |
| `gzac_t` | 应用分类参考字段画面设置档 | 参考字段画面设置（每语言别一笔） | `azzi650.4gl:84`–`:108` |
| `gzad_t` | 应用分类参考字段控制设置档 | 参考字段控制设置（每位置一笔） | `azzi650.4gl:109`–`:129` |
| `gzai_t` | 应用分类客制参考字段画面设置档 | 客制画面设置 | `azzi650.4gl:130`–`:152` |
| `gzaj_t` | 应用分类客制参考字段控制设置档 | 客制控制设置 | `azzi650.4gl:153`–`:173` |
| `gzcm_t` | 应用分类码行业别分配档 | 行业别（模块=7）的编号区间来源 | `azzi650.4gl:15914`–`:15917` |
| `gzzz_t` | 作业编号设置表 | 作业注册（读多写少：删/改状态） | `azzi650.4gl:63`、`:12499` |
| `gzzal_t` | 程序名称多语言记录表 | 作业名称（作业编号 → 程序名称） | `azzi650.4gl:12504` |
| `gzcbl_t` | 系统分类值多语言档 | 参考字段编号（990）的说明 | `azzi650.4gl:111`、`:16122` |
| `gzcal_t` | 系统分类码多语言档 | 系统分类码说明 | `azzi650.4gl:117`、`:16167` |
| `gzzy_t` | 语系数据表 | 语言别 ComboBox 来源 | `azzi650.4gl:16098`–`:16105` |
| `oocq_t` | （ACC 实际值表） | 仅计数、判「使用中」；本程序不写入 | `azzi650.4gl:6088` |

### 3.2 `gzaa_t` 单头逐字段

| 字段 | 中文名 | 类型 | 语义（源码用法） | 首次出现 |
|---|---|---|---|---|
| `gzaa001` | 应用分类（`lbl_gzaa001`） | number，必填，主键 | 分类号；新建时由模块推默认值；范围 1~30000，客制环境限 9000~9999 | `azzi650.4gl:60` |
| `gzaa002` | 系统标准（`lbl_gzaa002`） | varchar2 | Y=系统标准 / N=客制；新建默认：标准环境 Y，非标准环境 N；由 `gzaa001` 是否 9000~9999 反推 | `azzi650.4gl:64`、`:5767`、`:15880`–`:15885` |
| `gzaa003` | 允许录入多阶层结构（`lbl_gzaa003`） | varchar2 | Y=多阶层（走 `aooi300`）/ N=单层（走 `aooi301`）；新增默认 `"N"`；`oocq_t` 已有值且为 Y 时该栏位锁定 | `azzi650.4gl:65`、`:5781`、`:15795`–`:15799`、`:6087`–`:6093` |
| `gzaa004` | 模块（`lbl_gzaa004`） | varchar2 | SCC 18：1 集团/研发/进销存、2 制造、3 流通、4 财务、5 其它小模块、6 User自定、7 行业别；决定默认编号区间；非标准环境新增默认 `'6'` | `azzi650.4gl:59`、`:5779`、`:504` |
| `gzaa005` | 开启时一并显示单身数据（`lbl_gzaa005`） | varchar2 | 新增默认 `"N"`；存盘时随单头写入 | `azzi650.4gl:66`、`:5769`、`:6918` |
| `gzaastus` | 状态码（`lbl_gzaastus`） | varchar2 | SCC 17：Y 有效 / N 无效；新增默认 `"Y"`；变更时同步 `gzzz_t.gzzzstus` | `azzi650.4gl:68`、`:5770`、`:15401` |
| `gzaaownid` | 资料所有者（`lbl_ownid`） | varchar2 | 由 `cl_auth_belong_data()` 取得 | `azzi650.4gl:69`、`:6915` |
| `gzaaowndp` | 资料所有部门（`lbl_owndp`） | varchar2 | 同上 | `azzi650.4gl:71`、`:6915` |
| `gzaacrtid` | 资料录入者（`lbl_crtid`） | varchar2 | 新增时 = `g_user` | `azzi650.4gl:73`、`:5753` |
| `gzaacrtdp` | 资料录入部门（`lbl_crtdp`） | varchar2 | 新增时 = `g_dept` | `azzi650.4gl:75`、`:5754` |
| `gzaacrtdt` | 资料录入日期（`lbl_crtdt`） | timestamp | 新增时 = `cl_get_current()` | `azzi650.4gl:77`、`:5755` |
| `gzaamodid` | 最近更改者（`lbl_modid`） | varchar2 | 修改时 = `g_user` | `azzi650.4gl:78`、`:6071` |
| `gzaamoddt` | 最近更改日期（`lbl_moddt`） | timestamp | 修改时 = `cl_get_current()` | `azzi650.4gl:80`、`:6072` |

字典字段说明与 42s 标签一致处：`gzaa001 应用分类`、`gzaa002 系统标准`、`gzaa003 允许录入多阶层结构`、`gzaa004 模块`、`gzaa005 开启时一并显示单身数据`、`gzaastus 状态码`。

### 3.3 `gzaal_t` 单头多语言

| 字段 | 中文名 | 语义 | 首次出现 |
|---|---|---|---|
| `gzaal001` | 应用分类 | = `gzaa001` | `azzi650.4gl:232` |
| `gzaal002` | 语言别 | 键值，取 `g_dlang` | `azzi650.4gl:6947`–`:6949` |
| `gzaal003` | 说明（`lbl_gzaal003`） | 画面「说明」，多语言维护 | `azzi650.4gl:61`、`:12510`–`:12512` |
| `gzaal004` | 助记码（`lbl_glaal004`） | 画面「助记码」，42f 已 `hidden="1"` | `azzi650.4gl:62`、`:12510`–`:12513` |

维护方式：`cl_multitable(...,'gzaal_t')`（`azzi650.4gl:6955`、`:7038`），删除用 `cl_multitable_delete(...,'gzaal_t')`（`azzi650.4gl:13352`）。

### 3.4 `gzac_t` 参考字段画面设置（每语言别一笔）

主键 = (`gzac001`, `gzac002`)。证据：更新 `WHERE gzac001 = ... AND gzac002 = g_gzac_d_t.gzac002`（`azzi650.4gl:8199`–`:8201`）；新增前查重 `WHERE gzac001=... AND gzac002=...`（`azzi650.4gl:7277`–`:7281`）。

| 字段 | 中文名 | 语义 | 首次出现 |
|---|---|---|---|
| `gzac001` | 应用分类 | = `gzaa001` | `azzi650.4gl:6143`（外键更新） |
| `gzac002` | 语言别（`lbl_gzac002`） | 一等一语言别，ComboBox 来源 `gzzy_t` | `azzi650.4gl:85`、`:16098`–`:16107` |
| `gzac003`~`gzac022` | 参考字段一~二十（`lbl_gzac003`~`lbl_gzac022`） | 该位置在该语言别下的**显示标签/说明文字**（varchar2 500） | `azzi650.4gl:88`–`:107` |
| `gzac023` | 应用分类码（`lbl_gzac023`） | 画面上的分类码说明文字 | `azzi650.4gl:86` |
| `gzac024` | 上层应用分类码（`lbl_gzac024`） | 上层分类说明文字 | `azzi650.4gl:87` |

关键用法：`gzad002` 位置编号 N → 取 `gzac0` + (N+2) 作栏位名（1→gzac003 … 20→gzac022）。

- 取说明：`LET l_str_field_bef = (g_gzac2_d[l_ac].gzad002 +2 )USING '&&'`，再 `SELECT gzac0<l_str_field_bef> FROM gzac_t WHERE gzac001=... AND gzac002=g_dlang`（`azzi650.4gl:16113`–`:16118`）
- 客制同构：`SELECT gzai0<...> FROM gzai_t`（`azzi650.4gl:16756`–`:16761`）
- 若取不到，回落查 `gzcbl_t` 系统分类码 990 的说明（`azzi650.4gl:16119`–`:16124`）。

### 3.5 `gzad_t` 参考字段控制设置（每位置一笔，共 20 笔）

主键 = (`gzad001`, `gzad002`)。证据：`WHERE gzad001 = ... AND gzad002 = g_gzac2_d_t.gzad002`（`azzi650.4gl:8731`–`:8732`）；单笔查询 `WHERE gzad001=? AND gzad002=?`（`azzi650.4gl:8031`–`:8032`）。

| 字段 | 中文名（42s） | 语义（源码用法） | 首次出现 |
|---|---|---|---|
| `gzad001` | （应用分类，不在画面） | = `gzaa001` | `azzi650.4gl:6181` |
| `gzad002` | 参考字段编号（`lbl_gzad002`） | 位置 1..20；新建 ACC 时预插 20 笔（`'N','Y'`） | `azzi650.4gl:110`、`:16349`–`:16351` |
| `gzad003` | 显示否（`lbl_gzad003`） | Y/N；'N' 时清空 004~017 且全栏位关闭 | `azzi650.4gl:113`、`:16250`–`:16267` |
| `gzad004` | 可空白否（`lbl_gzad004`） | Y/N；gzad003='N' 时强制 'Y' | `azzi650.4gl:114`、`:16252` |
| `gzad005` | 数据源（`lbl_gzad005`） | SCC 33：1 系统分类码 / 2 建档开窗 / 3 自行录入 / 4 应用分类码 | `azzi650.4gl:115`、`:16274`–`:16341` |
| `gzad006` | 系统分类码（`lbl_gzad006`） | 数据源 1 时 = `gzca_t` 分类码；数据源 4 时 = 上层 ACC 分类号 | `azzi650.4gl:116`、`:16138`、`:16149` |
| `gzad007` | 建档开窗（`lbl_gzad007`） | 开窗名；1 → `q_gzcb001`；4 → `q_oocq002`；2 → 人工指定 | `azzi650.4gl:118`、`:16279`、`:16284` |
| `gzad008` | 校验带值（`lbl_gzad008`） | 校验名；1 → `v_gzcb002`；4 → `v_oocq002` | `azzi650.4gl:119`、`:16280`、`:16285` |
| `gzad009` | 形态（`lbl_gzad009`） | SCC 34：1 文本 / 2 数值；仅数据源 3 时开放，2 才开放范围 | `azzi650.4gl:123`、`:16318`、`:16330`–`:16340` |
| `gzad010` | 比较符号（最小值） | SCC 35，仅 `>,>=` | `azzi650.4gl:125`、`:678` |
| `gzad011` | 最小值（`lbl_gzad011`） | 与 013 比较，须 ≤ | `azzi650.4gl:126`、`:16212` |
| `gzad012` | 比较符号（最大值） | SCC 35，仅 `<,<=` | `azzi650.4gl:127`、`:677` |
| `gzad013` | 最大值（`lbl_gzad013`） | 与 011 比较，须 ≥ | `azzi650.4gl:128`、`:16228` |
| `gzad014` | 默认值（`lbl_gzad014`） | 该参考字段默认值 | `azzi650.4gl:124`、`:16270` |
| `gzad015` | 说明来源表（`lbl_gzad015`） | 说明来源表名（数据源 2 时开放） | `azzi650.4gl:120`、`:16303` |
| `gzad016` | 说明字段编号（`lbl_gzad016`） | 来源表中的说明栏位 | `azzi650.4gl:121`、`:16303` |
| `gzad017` | 说明来源表Key字段（`lbl_gzad017`） | 来源表中对应本值的 Key 栏位 | `azzi650.4gl:122`、`:16303` |

字典字段名/类型：`gzad001` number 必填、`gzad002` number 必填、`gzad003`~`gzad017` varchar2/number（`tt dict r.t gzad_t --fields`）。`gzadud001`~`gzadud030`（自定义字段）存在于表，但本程序未使用（见第 10 节）。

### 3.6 `gzai_t` / `gzaj_t` 客制参考字段

`gzai_t` 与 `gzac_t` 同构：

| 字段 | 中文名 | 首次出现 |
|---|---|---|
| `gzai001` | 应用分类（主键） | `azzi650.4gl:10081`（外键写入） |
| `gzai002` | 语言别（`lbl_gzai002`，主键） | `azzi650.4gl:131`、`:10162` |
| `gzai003`~`gzai022` | 客制参考字段一~二十（`lbl_gzai003`~`lbl_gzai022`） | `azzi650.4gl:132`–`:151` |

`gzaj_t` 与 `gzad_t` 同构：

| 字段 | 中文名（42s） | 首次出现 |
|---|---|---|
| `gzaj001` | （应用分类，主键，不在画面） | `azzi650.4gl:11290` |
| `gzaj002` | 客制参考字段编号（`lbl_gzaj002`，主键） | `azzi650.4gl:154`、`:16774`–`:16776` |
| `gzaj003` | 显示否 | `azzi650.4gl:157` |
| `gzaj004` | 可空白否 | `azzi650.4gl:158` |
| `gzaj005` | 数据源（SCC 33） | `azzi650.4gl:159` |
| `gzaj006` | 系统分类码 | `azzi650.4gl:160` |
| `gzaj007` | 建档开窗 | `azzi650.4gl:162` |
| `gzaj008` | 校验带值 | `azzi650.4gl:163` |
| `gzaj009` | 型态（SCC 34） | `azzi650.4gl:167` |
| `gzaj010` | 比较符号(最小值) | `azzi650.4gl:169` |
| `gzaj011` | 最小值 | `azzi650.4gl:170` |
| `gzaj012` | 比较符号(最大值) | `azzi650.4gl:171` |
| `gzaj013` | 最大值 | `azzi650.4gl:172` |
| `gzaj014` | 默认值 | `azzi650.4gl:168` |
| `gzaj015` | 说明来源表 | `azzi650.4gl:164` |
| `gzaj016` | 说明字段编号 | `azzi650.4gl:165` |
| `gzaj017` | 说明来源表Key字段 | `azzi650.4gl:166` |

主键证据：`WHERE gzai001 = ps_keys_bak[1] AND gzai002 = ps_keys_bak[2]`（`azzi650.4gl:13938`）；`WHERE gzaj001 = ps_keys_bak[1] AND gzaj002 = ps_keys_bak[2]`（`azzi650.4gl:13969`）；画面更新 `WHERE gzaj001=... AND gzaj002 = g_gzac4_d_t.gzaj002`（`azzi650.4gl:11293`–`:11294`）。

### 3.7 `gzcm_t` 行业别区间

| 字段 | 中文名（字典） | 语义 | 首次出现 |
|---|---|---|---|
| `gzcm001` | 行业别 | 与 `g_topind`（环境变数 `TOPIND`）比对 | `azzi650.4gl:16046` |
| `gzcm002` | 序号 | 排序键 `ORDER BY gzcm002 ASC` | `azzi650.4gl:16047` |
| `gzcm003` | 分配值 | **本程序未出现** | 无 |
| `gzcm004` | 起始值 | 区间下界 | `azzi650.4gl:15915`、`:16070` |
| `gzcm005` | 截止值 | 区间上界 | `azzi650.4gl:15916`、`:16070` |

使用条件：`p_gzaa004="7"`（行业别）且 `g_topind` 非空且非 `'sd'`（`azzi650.4gl:16039`–`:16082`）。

### 3.8 `gzzz_t` 作业注册 / `gzzal_t` 作业名称

| 字段 | 中文名（字典） | 本程序用法 | 首次出现 |
|---|---|---|---|
| `gzzz001` | 作业编号 | 由 `gzzz004` 反查带出（只读）；删除 ACC 时按此删除 | `azzi650.4gl:63`、`:12499`、`:13195`–`:13196` |
| `gzzz002` | 程序编号 | 固定过滤 `'aooi300' OR 'aooi301' OR 'aooi310'` | `azzi650.4gl:1649`、`:12501` |
| `gzzz004` | 额外参数 | 存 ACC 分类号（带双引号），比较前用 `s_chr_add_quotes()` 加引号 | `azzi650.4gl:1606`、`:16388`、`:16392` |
| `gzzzstus` | 状态码 | 状态变更（statechange）时同步更新 | `azzi650.4gl:15401` |
| `gzzal001` | 程序编号 | = `gzzz001` | `azzi650.4gl:12505` |
| `gzzal002` | 语言别 | = `g_lang` | `azzi650.4gl:12506` |
| `gzzal003` | 程序名称（`lbl_gzzal003`） | 画面「作业名称」 | `azzi650.4gl:67`、`:12504` |

运行库实证（`<测试环境>@<ENT>` 实查）：`gzzz001='aapi010'`, `gzzz002='aooi301'`, `gzzz004='"3211"'`，即 `gzzz004` 确实带双引号，与 `s_chr_add_quotes()` 的用法吻合（`azzi650.4gl:15800`、`:15890`、`:16388`、`:14766`、`:12498`）。

### 3.9 关系与主键汇总

```
gzaa_t (gzaa001)  1 ── n  gzaal_t (gzaal001, gzaal002=语言别)
                  1 ── n  gzac_t  (gzac001,  gzac002 =语言别)     ← 画面设置（标准）
                  1 ── n  gzad_t  (gzad001,  gzad002 =1..20)      ← 控制设置（标准）
                  1 ── n  gzai_t  (gzai001,  gzai002 =语言别)     ← 画面设置（客制）
                  1 ── n  gzaj_t  (gzaj001,  gzaj002 =1..20)      ← 控制设置（客制）
gzzz_t (gzzz001=作业编号, gzzz004=ACC 号带引号, gzzz002 ∈ {aooi300,aooi301,aooi310})
gzzal_t (gzzal001=作业编号, gzzal002=语言别)
oocq_t (oocqent=企业, oocq001=ACC 号, oocq002=值)  ← 实际值，本程序只读计数
```

外键同改证据：改 `gzaa001` 主键时依次 `UPDATE gzac_t/gzad_t/gzai_t/gzaj_t SET ...001 = 新值 WHERE ...001 = 旧值`（`azzi650.4gl:6143`、`:6180`、`:6216`、`:6252`）。

---

## 4. 参考字段的 20 个位置与控件型态

### 4.1 42s 逐字标签与控件种类分布

| 位置 | 字段 | 42s 标签原文（逐字） | 控件种类 |
|---|---|---|---|
| 1 | `gzac003` | 参考字段一ButtonEdit | ButtonEdit |
| 2 | `gzac004` | 参考字段二ButtonEdit | ButtonEdit |
| 3 | `gzac005` | 参考字段三ButtonEdit | ButtonEdit |
| 4 | `gzac006` | 参考字段四ButtonEdit | ButtonEdit |
| 5 | `gzac007` | 参考字段五ButtonEdit | ButtonEdit |
| 6 | `gzac008` | 参考字段六Edit | Edit |
| 7 | `gzac009` | 参考字段七Edit | Edit |
| 8 | `gzac010` | 参考字段八Edit | Edit |
| 9 | `gzac011` | 参考字段九Edit | Edit |
| 10 | `gzac012` | 参考字段十Edit | Edit |
| 11 | `gzac013` | 参考字段十一CheckBox | CheckBox |
| 12 | `gzac014` | 参考字段十二CheckBox | CheckBox |
| 13 | `gzac015` | 参考字段十三CheckBox | CheckBox |
| 14 | `gzac016` | 参考字段十四CheckBox | CheckBox |
| 15 | `gzac017` | 参考字段十五CheckBox | CheckBox |
| 16 | `gzac018` | 参考字段十六ComboBox | ComboBox |
| 17 | `gzac019` | 参考字段十七ComboBox | ComboBox |
| 18 | `gzac020` | 参考字段十八ComboBox | ComboBox |
| 19 | `gzac021` | 参考字段十九DateEdit | DateEdit |
| 20 | `gzac022` | 参考字段二十DateEdit | DateEdit |

依据：`azzi650.42s` 中 `lbl_gzac003`~`lbl_gzac022` 的字符串**本身**就含控件种类后缀；`gzai003`~`gzai022` 同分布（`lbl_gzai003`~`lbl_gzai022`）。

分布统计：ButtonEdit 5 个（1–5）、Edit 5 个（6–10）、CheckBox 5 个（11–15）、ComboBox 3 个（16–18）、DateEdit 2 个（19–20）。

### 4.2 源码如何按「画面元件种类」渲染

`l_ref_style` 是 formonly 栏位（不入库），由 `gzad002` 区间推导：

| `gzad002` 区间 | `l_ref_style` | 42f ComboBox 显示文字 |
|---|---|---|
| 1–5 | `'1'` | `1.ButtonEdit` |
| 6–10 | `'2'` | `2.Edit` |
| 11–15 | `'3'` | `3.CheckBox` |
| 16–18 | `'4'` | `4.ComboBox` |
| 19–20 | `'5'` | `5.DateEdit` |

依据（三处同逻辑）：
- 单笔填充 `azzi650_b_fill`：`azzi650.4gl:13592`–`:13606`
- 新增列 BEFORE INSERT：`azzi650.4gl:8422`–`:8436`
- 客制同构 `l_cref_style`：`azzi650.4gl:10988`–`:11003`、`:13757`–`:13769`

ComboBox 项目文字（含 `1.` 前缀）来自 42f 硬编码 Item：`azzi650.42f:484`–`:498`（`<Item name="1" text="1.ButtonEdit">` … `<Item name="5" text="5.DateEdit">`）。该栏位 `noEntry="1"`（`azzi650.42f:481`），只显示不可改。

### 4.3 源码如何按「型态」「数据源」校验

- **数据源=1（系统分类码）**：`gzad006` 必填（`cl_set_comp_required('gzad006',TRUE)`，`azzi650.4gl:16297`）；检核存在性 `SELECT COUNT(*) FROM gzca_t WHERE gzca001=?`（`azzi650.4gl:16138`–`:16139`，讯息 `azz-00023`）；检核有效 `gzcastus='Y'`（讯息 `sub-01302`，`azzi650.4gl:16142`–`:16144`）；并强制 `gzad007='q_gzcb001'`、`gzad008='v_gzcb002'`（`azzi650.4gl:16279`–`:16280`）。
- **数据源=4（应用分类码）**：`gzad006` 检核 `SELECT COUNT(*) FROM gzaa_t WHERE gzaa001=?`（讯息 `azz-00057`，`azzi650.4gl:16149`–`:16150`）；有效 `gzaastus='Y'`（讯息 `sub-01302`/`azzi650`，`azzi650.4gl:16153`–`:16155`）；并强制 `gzad007='q_oocq002'`、`gzad008='v_oocq002'`（`azzi650.4gl:16284`–`:16285`）。
- **数据源=2（建档开窗）**：开放 `gzad007/gzad008` 与 `gzad015/gzad016/gzad017`（`azzi650.4gl:16302`–`:16303`），清空 `gzad006`、`gzad009`~`gzad013`（`azzi650.4gl:16305`–`:16313`）。
- **数据源=3（自行录入）**：只开放 `gzad009`（`azzi650.4gl:16318`）；`gzad009='1'`（文本）清空范围栏位 010–013（`azzi650.4gl:16330`–`:16336`）；`gzad009='2'`（数值）开放 010–013（`azzi650.4gl:16338`–`:16340`）。
- **数值范围校验**：`azzi650_gzad011_chk` / `azzi650_gzad013_chk` 判 `gzad011 > gzad013` 报 `azz-00032`（`azzi650.4gl:16208`–`:16238`）；客制同构 `azzi650_gzaj011_chk` / `azzi650_gzaj013_chk`（`azzi650.4gl:16719`–`:16749`）。
- **建档开窗 / 校验带值的存在性与可用性**：`FROM dzca_t`（讯息 `azz-00025`）、`dzca001 NOT IN (SELECT dzcb001 FROM dzcb_t)`（`azz-00096`）（`azzi650.4gl:16176`–`:16183`）；`FROM dzcd_t`（`azz-00027`）、`dzcd005='1' AND dzcd001 IN (SELECT dzce001 FROM dzce_t GROUP BY dzce001 HAVING COUNT(dzce001)=1)`（`azz-00097`）（`azzi650.4gl:16188`–`:16193`）。
- **运行期真正渲染**（在下游程序，不在 azzi650）：`aooi300` 的 `aooi300_open_qry` 按 `gzad005` 分派——1→`q_gzcb001()`（`arg1=gzad006`）、2→`q_azzi650(gzad007)`（按名派发）、4→`q_oocq002()`（`arg1=gzad006`）（`aooi300.4gl:8022`–`:8066`）；按名派发表见 `q_azzi650.4gl:5`–`:26`。

---

## 5. 新建一个应用分类的完整流程

### 5.1 动作分派（`azzi650_ui_dialog`）

| Action | 行号 | 调用 |
|---|---|---|
| `insert` | `azzi650.4gl:1406`–`:1414` | `azzi650_insert()` |
| `modify` | `azzi650.4gl:1420`–`:1434` | `azzi650_modify()` |
| `modify_detail` | `azzi650.4gl:1435`–`:1449` | `azzi650_modify()` |
| `delete` | `azzi650.4gl:1391`–`:1400` | `azzi650_delete()`，之后 `azzi650_gen_q_azzi650()` |
| `app_cc` | `azzi650.4gl:1377`–`:1385` | `azzi650_app_cc()`（跑 aooi300/301） |
| `open_azzi910` | `azzi650.4gl:1450`–`:1455` | `azzi650_open_azzi910()` |

### 5.2 单头（`azzi650_insert` → `azzi650_input('a')`）

1. 清画面与 4 个单身数组、`INITIALIZE g_gzaa_m.*`（`azzi650.4gl:5728`–`:5735`）。
2. 公用栏位给值：owner/dept/crtid/crtdp/crtdt/modid/moddt/`gzaastus='Y'`（`azzi650.4gl:5751`–`:5758`）。
3. 一般栏位默认：`gzaa002='Y'`、`gzaa003='Y'`、`gzaa005='N'`（`azzi650.4gl:5767`–`:5769`）；客制 add-point 覆盖：非标准环境 `gzaa002='N'`、`gzaa004='6'`，且 `gzaa003='N'`（`azzi650.4gl:5774`–`:5781`）。
4. `CALL azzi650_input("a")`（`azzi650.4gl:5802`）。
5. 进 dialog 时强制从单头开始：`NEXT FIELD gzaa001`（`azzi650.4gl:12319`–`:12323`）。
6. 选「模块」→ `AFTER FIELD gzaa004` / `ON CHANGE gzaa004` 调 `azzi650_gzaa004_def_gzaa001()` 带出默认分类号（`azzi650.4gl:6623`–`:6624`、`:6636`–`:6637`）。
   - 标准环境不可选 `6`（User自定）：讯息 `azz-00253`（`azzi650.4gl:6601`–`:6609`）。
   - 标准环境（且 `g_topind` 空或 `'sd'`）不可选 `7`（行业别）：讯息 `azz-11141`（`azzi650.4gl:6611`–`:6620`）。
7. 输完分类号 → `AFTER FIELD gzaa001`：`azzi650_gzaa001_chk(p_cmd)` 查重/范围（`azzi650.4gl:6654`–`:6662`），再由 `azzi650_gzaa001_ref(p_cmd)` 反推 `gzaa002` 并从 `gzzz_t`/`gzzal_t` 带出「作业编号/作业名称」（`azzi650.4gl:6663`、`:15877`–`:15899`），再由 `azzi650_set_no_entry(p_cmd)` 控制栏位可输入否（`azzi650.4gl:6664`）。
8. `AFTER INPUT` 存单头（`azzi650.4gl:6890`–`7073`）：
   - 先补 `gzad_t`/`gzaj_t` 各 20 笔：`azzi650_ins_gzad()`（`azzi650.4gl:6908`→`:16346`–`:16352`）、`azzi650_ins_gzaj()`（`azzi650.4gl:6909`→`:16771`–`:16777`）
   - `cl_auth_belong_data()` 取资料所有者/部门（`azzi650.4gl:6914`–`:6915`）
   - `INSERT INTO gzaa_t (gzaa004,gzaa001,gzaa002,gzaa003,gzaa005,gzaastus,gzaaownid,gzaaowndp,gzaacrtid,gzaacrtdp,gzaacrtdt,gzaamodid,gzaamoddt)`（`azzi650.4gl:6918`–`:6919`）——**注意：`gzzz001` 不写入 gzaa_t**
   - 多语言写 `gzaal_t`：`cl_multitable(...,'gzaal_t')`（`azzi650.4gl:6955`）
   - `s_transaction_end('Y','0')` 提交（`azzi650.4gl:6973`）、`g_master_insert = TRUE`（`azzi650.4gl:6986`）、`p_cmd = 'u'`（`azzi650.4gl:6988`）

### 5.3 参考字段画面设置（页签 3）

- 容器：`INPUT ARRAY g_gzac_d FROM s_detail1.*`（`azzi650.4gl:7082`）
- 新增一列 = 新增一个语言别：`AFTER INSERT` 先查重（`gzac001+gzac002`，`azzi650.4gl:7277`–`:7281`），再 `azzi650_insert_b('gzac_t',gs_keys,"'1'")`（`azzi650.4gl:7293`）
- 实际 INSERT 语句在 `azzi650_insert_b` 内：`INSERT INTO gzac_t (gzac001,gzac002,gzac023,gzac024,gzac003…gzac022)`（`azzi650.4gl:14036`–`:14045`）
- 修改：`UPDATE gzac_t SET (...)`（`azzi650.4gl:8196`–`:8198`），`WHERE gzac001=... AND gzac002=g_gzac_d_t.gzac002`（`azzi650.4gl:8199`–`:8201`）
- 删除限制：`BEFORE DELETE`（`azzi650.4gl:7331`–`:7401`）

### 5.4 参考字段控制设置（页签 4）

- 容器：`INPUT ARRAY g_gzac2_d FROM s_detail2.*`（`azzi650.4gl:8336`）
- 新增默认：`gzad003='N'`、`gzad004='Y'`、`gzad005='2'`（`azzi650.4gl:8395`–`:8397`）
- 每列的栏位开关全由 `azzi650_gzad_entry_set()` 决定（`azzi650.4gl:16240`–`:16344`；调用点 `azzi650.4gl:8419`、`:8525`、`:8899`、`:8925`、`:8951`、`:9262`）
- `gzad002` 一改就重算 `l_ref_style` 并重取说明（`azzi650.4gl:8422`–`:8436`、`azzi650.4gl:8805`–`:8822`）
- 存盘：`azzi650_insert_b('gzad_t',gs_keys,"'2'")`（`azzi650.4gl:8657`）/ `UPDATE gzad_t SET (...)`（`azzi650.4gl:8728`–`:8732`）/ `azzi650_update_b('gzad_t',...)`（`azzi650.4gl:8768`）
- 「数据源 / 开窗 / 校验 / 形态 / 比较 / 默认值 / 说明来源表」的联动全部集中在此函数，逐条行号见第 4.3 节。
- 有异动时置 `g_chk_azzi650 = TRUE`（`azzi650.4gl:8612`、`:8688`、`:8799`、`:11174`、`:11250`、`:11361`），退出 dialog 后触发 `azzi650_gen_q_azzi650()`（`azzi650.4gl:12440`–`:12444`）。

### 5.5 客制页签（页签 5/6）

- 画面设置：`INPUT ARRAY g_gzac3_d`（`azzi650.4gl:9731`），存入 `gzai_t`（`azzi650.4gl:10010`、`:10081`）
- 控制设置：`INPUT ARRAY g_gzac4_d`（`azzi650.4gl:10909`），存入 `gzaj_t`（`azzi650.4gl:11219`、`:11290`）
- 标准环境（`g_dgenv='s'`）隐页签：`cl_set_comp_visible("page_4,page_5",FALSE)`（`azzi650.4gl:500`–`:502`）

### 5.6 存盘后的收尾

- `AFTER DIALOG` 一致性检查：`azzi650_next_field()`（有标签却 `gzad003='N'`）→ 讯息 `azz-00070` 并 `NEXT FIELD gzad003`（`azzi650.4gl:12343`–`:12351`）；`azzi650_next_field2()` 同逻辑对客制（`azzi650.4gl:12352`–`:12360`）
- `azzi650_insert` 末段：刷新 browser、重取单头 reference、遮罩处理、`azzi650_msgcentre_notify('insert')`（`azzi650.4gl:5867`–`:5906`）

### 5.7 `azzi650_insert/modify/delete` 与 `azzi650_*_b` 的分工

| 函数 | 行号 | 职责 |
|---|---|---|
| `azzi650_insert` | `5715`–`5908` | 新增：设默认值、开 `azzi650_input('a')` 输入、收尾刷新 |
| `azzi650_modify` | `5914`–`6336` | 修改：先 `azzi650_chk_data_exist_pre` 确认存在（`5965`）、`azzi650_action_chk` 判断可改否（`6013`）、主键变更时级联改 4 张单身的 FK（`6143`、`6180`、`6216`、`6252`）、`UPDATE gzaa_t` 只更新 status/modid/moddt（`6109`–`:6110`） |
| `azzi650_delete` | `13060`–`13404` | 删除：确认框后按 `gzaa_t → gzzz_t → gzzal_t → gzac_t → gzad_t → gzai_t → gzaj_t → gzaal_t` 顺序删（`13176`、`13195`、`13208`、`13226`、`13253`、`13276`、`13299`、`13352`） |
| `azzi650_insert_b` | `14010`–`14186` | 单身新增「同步新增到同层 table」：按 `ps_page`（`'1'`~`'4'`）分别 `INSERT INTO gzac_t/gzad_t/gzai_t/gzaj_t`（`14036`、`14073`、`14109`、`14146`） |
| `azzi650_update_b` | `14192`–`14467` | 单身「同层 table 连动更新」（`14240`、`14298`、`14354`、`14411`） |
| `azzi650_delete_b` | `13853`–`14004` | 单身删除「同层 table 连动删除」（`13878`、`13905`、`13936`、`13967`） |
| `azzi650_key_update_b` | `14473`–`14493` | 单身 key 变更后的连动 |
| `azzi650_key_delete_b` | `14499`–`14521` | 单身 key 删除后的连动 |
| `azzi650_b_fill` | `13410`–`13847` | 从 `gzac_t/gzad_t/gzai_t/gzaj_t` 读回 4 个数组；`l_ref_style` 在此重算（`13592`–`:13606`） |
| `azzi650_fetch` / `azzi650_query` | `5574`–`5709` / `5473`–`5568` | 单头浏览取数/查询 |

---

## 6. 编号规则（`gzaa001`）

### 6.1 42s 原文（画面提示）

| 键 | 原文 |
|---|---|
| `lbl_str_3` | `应用分类范围说明：` |
| `lbl_str_1` | `集团/研发/销进存：1~999，制造：1000~1999，流通：2000~2999，财务：3000~3999` |
| `lbl_str_2` | `其它小模块：8000~8999，客制：9000~9999，行业别：10000~30000` |

依据：`azzi650.42s`（`lbl_str_1`/`lbl_str_2`/`lbl_str_3`）；42f 位置 `azzi650.42f:143`、`:146`、`:158`。

### 6.2 源码真正执行的查重与范围校验（`azzi650_gzaa001_chk`）

| 序 | 逻辑 | 讯息 | 行号 |
|---|---|---|---|
| 1 | 新增、或修改且分类号有变时，才做以下检查 | — | `15811` |
| 2 | 查重 `SELECT COUNT(*) FROM gzaa_t WHERE gzaa001 = '<值>'` | `std-00004` | `15812` |
| 3 | 非标准环境（`g_dgenv != 's'`）必须落在 9000~9999 | `azz-00031` | `15815`–`:15824` |
| 4 | 必须 ≤ 30000 | `azz-00033` | `15826`–`:15834` |
| 5 | 必须 > 0 | `aqc-00011` | `15835`–`:15843` |

`azzi650_gzaa001_chk_1(p_gzaa001)` 是同一套规则的参数化副本（`azzi650.4gl:15849`–`:15875`），用于别处（如复制/带入）。

### 6.3 默认值产生规则（`azzi650_gzaa004_def_gzaa001`）

| `gzaa004` 模块 | 默认起始 | 区间 | 行号 |
|---|---|---|---|
| 1 | 1 | 1–999（取 max+1，满则找空号） | `15924`–`:15939` |
| 2 | 1000 | 1000–1999 | `15940`–`:15955` |
| 3 | 2000 | 2000–2999 | `15956`–`:15971` |
| 4 | 3000 | 3000–3999 | `15972`–`:15987` |
| 5 | 8000 | 8000–8999 | `15988`–`:16003` |
| 6 | 9000 | 9000–9999 | `16004`–`:16019` |
| 7 | 由 `gzcm_t` 决定 | 行业别多区间 | `16039`–`:16082` |

- 算法：`SELECT max(gzaa001) ... WHERE gzaa004 = ?` 再 +1；超出上界则 `SELECT min(gzaa001+1) ... AND gzaa001+1 NOT IN (select gzaa001 FROM gzaa_t)` 补空号；仍超界回绕到区间起点（如 `15932`–`:15938`）。
- 模块 7（行业别）：`g_topind` 为空或 `'sd'` 时**不自动编号**（`RETURN r_gzaa001`，`16040`–`:16041`）；否则读 `gzcm_t` 的 `gzcm004/gzcm005` 逐区间取 max+1（`16044`–`:16080`）。
- 模块 7 的旧逻辑（10000–30000 固定区间）已整段注释（`16021`–`:16036`），被 `#190401-00028#1` 改为按 `gzcm_t` 带值（`16038`–`:16082`）。

### 6.4 与 42s 提示的差异（事实陈述）

- 42s `lbl_str_2` 写「行业别：10000~30000」，而源码现行逻辑对模块 7 走 `gzcm_t` 区间（`16044`–`:16080`），固定 10000–30000 的代码已注释（`16021`–`:16036`）。仅 `gzaa001 > 30000` 仍报 `azz-00033`（`15826`–`:15834`）。

---

## 7. 生成 / 副作用

| 问题 | 事实 | 依据 |
|---|---|---|
| 存盘时是否写 `gzzz_t`（作业编号→程序名称） | **不写。** 本程序对 `gzzz_t` 无任何 `INSERT`/`UPDATE`（仅 `SELECT`）；`gzzz001` 只是画面派生栏位，不写入 `gzaa_t` | `azzi650.4gl:63`、`:6918`、`:12499`、`:15891`、`:14767`（全为 SELECT）；`INSERT INTO gzzz` 全文 0 笔 |
| 删除时对 `gzzz_t` 的写入 | **会删。** 删除 ACC 时 `DELETE FROM gzzz_t WHERE gzzz001 = g_gzaa_m.gzzz001`，并连带 `DELETE FROM gzzal_t` | `azzi650.4gl:13195`–`:13206`、`:13208`–`:13219` |
| 状态变更时对 `gzzz_t` 的写入 | **会改。** `UPDATE gzzz_t SET gzzzstus = lc_state WHERE gzzz001 = g_gzaa_m.gzzz001` | `azzi650.4gl:15401`–`:15402` |
| 是否调用程序产生 | **会。** `azzi650_app_cc()`：`gzaa003='Y'` → 跑 `aooi300`，否则 `aooi301`；以 `{prog,param[]}` JSON 经 `cl_cmdrun()` 起作业 | `azzi650.4gl:15795`–`:15803` |
| 是否调用 `azzi910` | **会。** `azzi650_open_azzi910()`：先用 `gzzz004` 反查是否已注册，已注册则带 `gzzz001` 调 `azzi910`；未注册则弹提示后调 `azzi910`（传 ACC 号） | `azzi650.4gl:16389`–`:16425` |
| 是否写 `gzzy_t` | **不写。** 仅 `SELECT gzzy001,gzzy002 FROM gzzy_t` 组语言别 ComboBox | `azzi650.4gl:16098`–`:16105` |
| 是否写 `oocq_t` / `oocql_t` | **本程序（azzi650.4gl）不写** `oocq_t`，只 `SELECT COUNT(*) FROM oocq_t WHERE oocq001=...` 用于锁定 `gzaa003` | `azzi650.4gl:6088`–`:6089` |
| 实际值存放的证据 | 本程序内可证：`oocq_t.oocq001`=分类、`oocq_t.oocq002`=值；开窗 `q_oocq002` 的 SQL 为 `WHERE oocqent = <ent> AND oocq001 = '<arg1>' AND oocqstus='Y'`，说明来源 `oocql_t.oocql004`（`oocql003 = g_dlang`） | `azzi650.4gl:6088`、`:16284`；`q_oocq002.4gl:573` |
| 值维护在哪里 | 子程序 `azzi650_01`（應用分類碼開窗）会写 `oocq_t`：`INSERT INTO oocq_t (oocqent,oocq001,oocq002)`、`UPDATE oocq_t SET (oocq001,oocq002)`、`DELETE FROM oocq_t`；`oocql_t` 由 `cl_multitable(...,'oocql_t')` 维护 | `azzi650_01.4gl:2387`–`:2393`、`:2460`、`:2319`、`:1875`、`:1276`、`:1206`、`:1621` |
| 「使用中」检查 | **只有一处**：修改时若 `oocq_t` 已有该分类的值且 `gzaa003='Y'`，则锁住 `gzaa003` 栏位（`cl_set_comp_entry('gzaa003',FALSE)`） | `azzi650.4gl:6087`–`:6093` |
| 修改/删除前行为检查 `azzi650_action_chk` | **恒返回 TRUE**，无内建限制 | `azzi650.4gl:15696`–`:15710`（`RETURN TRUE` 在 `15708`） |
| 「数据是否存在」检查 `azzi650_chk_data_exist` | 只把传入 SQL 改写成 `SELECT COUNT(1) FROM <table> <where>` 并 PREPARE，供修改前确认该 ACC 仍存在 | `azzi650.4gl:521`–`:593`（PREPARE 在 `584`；使用在 `368`、`5965`） |
| 删除限制 | 客制环境（`g_dgenv='c'`）下，`gzaa002='Y'`（系统标准）不允许删除，讯息 `azz-00030` | `azzi650.4gl:13147`–`:13157` |
| 删除前的确认框 | `cl_ask_del_master()`，并在其前 `azzi650_show()` 两次（注释说明 FETCH 会清掉 `gzzz001`，导致删不到 azzi910 资料） | `azzi650.4gl:13137`–`:13144` |
| 动态产生开窗 | `azzi650_gen_q_azzi650()` → `RUN "$FGLRUN $AZZ/42r/azzp071 2"`；在 `delete` 动作后（`1397`）与「控制设置有异动」后（`12442`）触发 | `azzi650.4gl:16991`–`:16996` |
| 异动历程 | 单头修改/状态变更/删除均写 `cl_log_modified_record()` | `azzi650.4gl:7059`、`:15385`、`:13325` |
| 消息中心 | 每个动作结尾 `azzi650_msgcentre_notify()` | `azzi650.4gl:5904`、`:6332`、`:13402`、`:15419` |

结论（明确表述）：**azzi650 不写 `oocq_t`，ACC 的值由运行期维护作业（aooi300/aooi301/aooi310，及其调用的 `azzi650_01` 开窗）写入 `oocq_t`；azzi650 只在修改时读取 `oocq_t` 计数用于锁定 `gzaa003`。** 依据：`azzi650.4gl:6088`、`:16284`；`azzi650_01.4gl:2387`；`aooi300.4gl:8022`–`:8066`。

---

## 8. 代码里如何消费

### 8.1 `cl_set_combo_acc(field, oocq001)`

- 定义：`PUBLIC FUNCTION cl_set_combo_acc(ps_field_name,pc_oocq001)`（`cl_set_combo.4gl:179`）
- 参数：`ps_field_name` = 画面栏位名；`pc_oocq001` = 应用分类号（`LIKE oocq_t.oocq001`）（`cl_set_combo.4gl:183`）
- 语义：先 `SELECT DISTINCT oocq001 FROM oocq_t WHERE oocq001=pc_oocq001 AND oocqent=g_enterprise` 确认分类存在（`cl_set_combo.4gl:195`–`:197`）；再用 cursor 取 `oocq002` + `oocql004`（语言别 `g_dlang`），条件 `oocqstus='Y'`、`oocqent=g_enterprise`，`ORDER BY oocq002`（`cl_set_combo.4gl:200`–`:209`）；组装成 `value/label_tag/label` 后 `cl_set_combo_detail()` 绑到控件（`cl_set_combo.4gl:219`–`:227`）
- 实体调用例：`CALL cl_set_combo_acc('b_rtja094','2160')`（`artq620.4gl:867`）、`CALL cl_set_combo_acc('b_rtja096','2162')`（`artq620.4gl:868`）

```4gl
# 把 ACC 2160 的所有有效值绑到下拉框 b_rtja094
CALL cl_set_combo_acc('b_rtja094','2160')
```

### 8.2 `s_desc_get_acc_desc(p_oocq001,p_oocq002)`

- 定义：`PUBLIC FUNCTION s_desc_get_acc_desc(p_oocq001,p_oocq002)`（`s_desc.4gl:681`）
- 返回值：`r_ref LIKE type_t.chr500`（`s_desc.4gl:684`）
- 语义：`SELECT oocql004 FROM oocql_t WHERE oocqlent=g_enterprise AND oocql001=p_oocq001 AND oocql002=p_oocq002 AND oocql003=g_dlang`，取不到返回 NULL（`s_desc.4gl:687`–`:695`）
- 实体调用例：`CALL s_desc_get_acc_desc('3211',g_master.l_apca007) RETURNING g_master.l_apca007_desc`（`aapp320.4gl:1061`）

```4gl
CALL s_desc_get_acc_desc('3211', g_master.l_apca007)
     RETURNING g_master.l_apca007_desc
DISPLAY BY NAME g_master.l_apca007_desc
```

### 8.3 `s_azzi650_chk_exist(p_oocq001,p_oocq002)` / `s_azzi650_chk_exist_and_desc(...)`

- 定义：`PUBLIC FUNCTION s_azzi650_chk_exist(p_oocq001,p_oocq002)`（`s_azzi650.4gl:130`）；`PUBLIC FUNCTION s_azzi650_chk_exist_and_desc(p_oocq001,p_oocq002)`（`s_azzi650.4gl:217`）
- 返回：`TRUE/FALSE`（后者另返回 `r_oocql004`）（`s_azzi650.4gl:133`、`:220`–`:221`）
- 语义（以 `chk_exist` 为例，`s_azzi650.4gl:130`–`:204`）：
  1. `p_oocq002` 为空时直接放行（因应开账，`s_azzi650.4gl:142`–`:144`）
  2. 两个参数任一为空 → `sub-00001`（`s_azzi650.4gl:147`–`:156`）
  3. `SELECT oocqstus FROM oocq_t WHERE oocqent=g_enterprise AND oocq001=? AND oocq002=?`（`s_azzi650.4gl:158`–`:161`）
  4. `oocqstus='N'` → `sub-00295`，并把「作业名称[程序号]」放进 `replace[1]` 与 `exeprog`（`s_azzi650.4gl:162`–`:176`）
  5. 查无（`SQLCODE=100`）→ `sub-00294`（`s_azzi650.4gl:177`–`:191`）
  6. 其它 SQL 错 → 原样抛 SQLCODE（`s_azzi650.4gl:192`–`:200`）
- 作业名称由 `s_azzi650_chk_exit_get_program(p_gzzz004)` 反查：`gzzz_t`（`gzzz002 ∈ {aooi300,aooi310,aooi301}` 且 `gzzz004=加引号的分类号`）→ `gzzz001` → `gzzal_t.gzzal003`，组成 `名称[作业编号]`；查无则回 `[aooi301]`（`s_azzi650.4gl:75`–`:118`，尤其 `96`–`:98`、`:104`–`:109`）
- `chk_exist_and_desc` 用 `oocq_t LEFT JOIN oocql_t ... AND oocql003 = g_dlang` 一次取状态与说明（`s_azzi650.4gl:239`–`:243`）
- 实体调用例：`IF NOT s_azzi650_chk_exist('3211',g_master.l_apca007) THEN`（`aapp320.4gl:1052`）

```4gl
IF NOT s_azzi650_chk_exist('3211', g_master.l_apca007) THEN
   LET g_master.l_apca007 = g_master_o.l_apca007
   CALL s_desc_get_acc_desc('3211', g_master.l_apca007)
        RETURNING g_master.l_apca007_desc
   NEXT FIELD CURRENT
END IF
```

### 8.4 `q_oocq002` / `q_oocq002_<N>`

- 通用版 `q_oocq002.4gl`：SQL 固定带 `WHERE oocqent = <g_enterprise> AND oocq001 = '<g_qryparam.arg1>' AND oocqstus='Y'`，说明取 `oocql004`（`oocql003 = g_dlang`），`ORDER BY oocq002`（`q_oocq002.4gl:573`、`:597`）
- 调用协议（由调用方填 `g_qryparam`）：`arg1` = ACC 分类号、`default1` = 当前值、`return1` = 回传值。azzi650 侧对数据源=4 固定写入 `gzad007='q_oocq002'`、`gzad008='v_oocq002'`（`azzi650.4gl:16284`–`:16285`）
- 运行期实际调用：`aooi300` 数据源=4 分支 `LET g_qryparam.arg1 = l_gzad006` → `CALL q_oocq002()` → 取 `g_qryparam.return1`（`aooi300.4gl:8055`–`:8063`）
- 按名派发：`gzad007` 的值交给 `q_azzi650(lc_form)`，其 `CASE` 白名单里含 `q_oocq002`（`q_azzi650.4gl:18`）；数据源=2 分支即 `CALL q_azzi650(l_gzad007)`（`aooi300.4gl:8051`）
- `<N>` 变体：`com/qry/4gl` 下 `q_oocq002*.4gl` 共 **69** 个文件 = 本体 `q_oocq002.4gl` 1 个 + 变体 `q_oocq002_<后缀>` 68 个；多数变体把 ACC 号**写死**在 SQL 里，例如 `q_oocq002_209.4gl` 为 `AND oocq001 = '209'`、`q_oocq002_2102.4gl` 为 `AND oocq001 = '2102'`。**后缀不等于分类号**：`q_oocq002_2.4gl` 写死的是 `oocq001 = '3005'`；`q_oocq002_20.4gl` 则完全不带 `oocq001` 条件（默认 `gi_cons_where = " 1=1"`，`q_oocq002_20.4gl:121`）。依据：`q_oocq002_2.4gl`、`q_oocq002_20.4gl:121`、`q_oocq002_209.4gl`、`q_oocq002_2102.4gl` 实查。

```4gl
# 通用 ACC 开窗（ACC 号由 g_qryparam.arg1 传入）
INITIALIZE g_qryparam.* TO NULL
LET g_qryparam.state   = 'c'
LET g_qryparam.reqry   = FALSE
LET g_qryparam.default1 = g_master.l_apca007
LET g_qryparam.arg1     = '3211'
CALL q_oocq002()
LET g_master.l_apca007 = g_qryparam.return1
```

---

## 9. 易错点

1. **参考字段数上限 = 20。** 硬上限体现在：新建 ACC 预插 20 笔（`FOR l_gzad002 = 1 TO 20`，`azzi650.4gl:16349`），客制同样 20 笔（`azzi650.4gl:16774`），`gzac_t` 的栏位只到 `gzac022`（`azzi650.4gl:88`–`:107`），`gzai_t` 只到 `gzai022`（`azzi650.4gl:132`–`:151`），字典中 `gzac_t`/`gzai_t` 也只列到 022/024。想加第 21 个字段必须改表结构与程序，配置层做不到。
2. **位置编号与栏位号的偏移是 +2。** `gzad002` 位置 N 对应 `gzac0(N+2)`；代码用 `(gzad002 + 2) USING '&&'` 拼栏位名（`azzi650.4gl:16113`、`16756`），改这一段极易错位。
3. **「显示否」与「有标签」必须一致，否则存盘报 azz-00070。** `gzad003='N'` 但 `gzac03x` 有标签 → `azzi650_next_field` 返回 FALSE（`azzi650.4gl:16465`–`:16624`），`AFTER DIALOG` 报错并把光标拉回 `gzad003`（`azzi650.4gl:12343`–`:12351`）。客制侧同（`azzi650.4gl:16817`–`:16976`、`:12352`–`:12360`）。
4. **数据源决定哪些栏位能填，且会被程序强制改写。** 数据源=1 会强制把 `gzad007/gzad008` 覆盖成 `q_gzcb001/v_gzcb002`（`azzi650.4gl:16279`–`:16280`）；数据源=4 覆盖成 `q_oocq002/v_oocq002`（`azzi650.4gl:16284`–`:16285`）；数据源=3 会清空 006~008、015~017（`azzi650.4gl:16320`–`:16326`）。手填这两栏在 1/4 下会被冲掉。
5. **「形态」只在数据源=3 时可用。** 数据源为 1/2/4 时 `gzad009` 被清空且关闭（`azzi650.4gl:16244`、`:16289`）；且只有 `gzad009='2'`（数值）才开放比较符号/最小值/最大值（`azzi650.4gl:16338`–`:16340`）。
6. **比较符号方向固定。** 最小值只用 `>,>=`、最大值只用 `<,<=`（`azzi650.4gl:677`–`:678`、`:681`–`:682`）；最小值 > 最大值报 `azz-00032`（`azzi650.4gl:16212`–`:16217`）。
7. **数据源=1 与 =4 的分类码不是同一张表。** =1 检核 `gzca_t`（`azzi650.4gl:16138`）；=4 检核 `gzaa_t`（`azzi650.4gl:16149`）。填错表必报 `azz-00023` / `azz-00057`。
8. **开窗/校验必须存在且必须「无子档」或「子档唯一」。** `dzca001 NOT IN (SELECT dzcb001 FROM dzcb_t)` 才合法（`azz-00096`，`azzi650.4gl:16180`–`:16183`）；`dzcd005='1'` 且子档只有 1 笔才合法（`azz-00097`，`azzi650.4gl:16192`–`:16193`）。
9. **标准环境看不到客制两个页签。** `g_dgenv='s'` 时 `cl_set_comp_visible("page_4,page_5",FALSE)`（`azzi650.4gl:500`–`:502`）。找不到页签先查环境变数 `DGENV`（`azzi650.4gl:492`–`:494`）。
10. **标准 vs 客制的编号与模块限制。** 非标准环境新建分类号必须 9000~9999（`azz-00031`，`azzi650.4gl:15815`–`:15824`），且模块默认被设成 `'6'`（`azzi650.4gl:5779`）；标准环境不能选模块 6（`azz-00253`，`azzi650.4gl:6601`）和 7（`azz-11141`，`azzi650.4gl:6611`）。
11. **客制环境不能删「系统标准」。** `g_dgenv='c'` 且 `gzaa002='Y'` → `azz-00030`（`azzi650.4gl:13147`–`:13157`）。
12. **客制环境下分类号/系统标准/模块会被锁。** `g_dgenv='c'` 时：`gzaa004<>'6'` 则 `gzaa001` 关闭；`gzaa002,gzaa004` 一律关闭（`azzi650.4gl:14759`–`:14764`）。
13. **语言别是 `gzac_t`/`gzai_t` 的主键之一，且取的是 `g_dlang`。** 新增画面设置时必须先给语言别，否则查重 `WHERE gzac002=...` 落空（`azzi650.4gl:7277`–`:7281`）；读取一律带 `gzac002 = g_dlang`（`azzi650.4gl:16116`、`:16464`）。
14. **`gzzz001` 是派生值，不是 gzaa 栏位。** `INSERT INTO gzaa_t` 的栏位清单里没有它（`azzi650.4gl:6918`）；它由 `gzzz004 = 加引号的 gzaa001` 反查得到（`azzi650.4gl:15890`–`:15894`、`:12498`–`:12502`、`:14766`–`:14770`）。误以为存盘会写作业编号，就会以为「新增分类后作业自动注册」——实际必须另外跑 `azzi910`（`azzi650.4gl:16363`–`:16427`）。
15. **`gzzz004` 存的是带双引号的串。** 所有比较都要先 `s_chr_add_quotes()`（`azzi650.4gl:15800`、`:15890`、`:16388`、`:14766`、`:12498`）；运行库实查值为 `"3211"` 形态。手工拼 SQL 少一层引号会查不到。
16. **删 ACC 会连带删作业注册。** `DELETE FROM gzzz_t WHERE gzzz001 = g_gzaa_m.gzzz001` + `DELETE FROM gzzal_t`（`azzi650.4gl:13195`、`:13208`），且此删除**不检查 `oocq_t` 是否已有值**；删完再想恢复，必须重跑 `azzi910`。
17. **`gzaa003` 一旦有值就被锁。** `oocq_t` 有该分类的值且 `gzaa003='Y'` → 该栏位不可改（`azzi650.4gl:6087`–`:6093`）。要改「允许多阶层」必须先清掉值或先把 `gzaa003` 置 N（但置 N 又受上一条件限制，只能先从 N 起步）。
18. **`azzi650_action_chk` 是空壳。** 恒 TRUE（`azzi650.4gl:15708`），别指望它挡住任何修改/删除。
19. **改了控制设置必须重生产开窗。** `g_chk_azzi650` 在 6 处置 TRUE（`azzi650.4gl:8612`、`:8688`、`:8799`、`:11174`、`:11250`、`:11361`），退出 dialog 后才跑 `azzp071`（`azzi650.4gl:12440`–`:12444`、`:16993`）；中途异常退出则不重生成，开窗会用到旧定义。
20. **助记码已隐藏。** `gzaal004` 与 `lbl_gzaal004` 都是 `hidden="1"`（`azzi650.42f:170`、`:173`），对应 `#200406-00010#27`（`azzi650.4gl:21`）。
21. **42s 标签本身就写着控件种类。** 「参考字段十一CheckBox」这类文本是 42s 原文（不是拼接错误）；真正决定画面元件的是 `gzad002` 区间 → `l_ref_style`（`azzi650.4gl:13592`–`:13606`）。改标签时不要把后缀删掉，否则与原厂语系档不一致。
22. **标准页签与客制页签的中文不完全相同。** 形态/型态、全角/半角括号、`系统分类码说明`/`说明` 三处差异（见 2.4 节末），写文档或做对照时不能互相套用。

---

## 10. 未解 / 待确认

1. **`com/**` 公共库的来源环境不一致。** `<测试环境>` 镜像没有 `com` 目录（`erp` 下仅 59 个模块目录 + `azz`），`s_azzi650.4gl`、`s_desc.4gl`、`cl_set_combo.4gl`、`q_oocq002*.4gl`、`q_azzi650.4gl` 均取自 `<对照环境>` 镜像。两环境的这些公共库是否同版，**未验证**；本文第 8 节所有 `com/**` 行号以 `<对照环境>` 镜像为准。
2. **`gzcm003`（分配值）在本程序全文未出现**，其在行业别编号规则中的作用未确认。
3. **`gzadud001`~`gzadud030` / `gzacud001`~`gzacud030` / `gzaiud*` / `gzajud*`（自定义字段）** 存在于表结构（字典字段清单），但 `azzi650.4gl` 中未出现任何引用；是否由其他程序维护未确认。
4. **`azzi650_s01.42f`（950 字节）** 是 `azzi650_show_msg` 用的提示窗口，本次未展开分析（`azzi650.4gl:16638`–`:16654`）。
5. **`azzi650_next_field` / `azzi650_next_field2` 的调用点只有 `AFTER DIALOG` 两处**（`azzi650.4gl:12343`、`:12352`）；是否还有别处（如 `input.next_field` add-point 客制）调用，未穷举。
6. **`azzi910` 内部的注册写入逻辑**未阅读（本程序只 `cl_cmdrun` 调用，见 `azzi650.4gl:16394`–`:16397`、`:16421`–`:16424`），故「作业编号如何生成、`gzzal_t` 由谁写」不在本文范围。
7. **`azzi650_01` 的画面只有 6 个标签**（`多选`/`应用分类`/`应用分类码`/`说明`/`第`/`项(共`/`项)`），42s 中无 page 标签，是否为单页无页签，仅从 42f（4073 字节，最小画面）推断，未逐控件核对布局。
8. **42s 中不含 `cmt_*` 注释串**（如 `azzi650.cmt_page_4`），画面页签的 tooltip/说明文字未提取。
9. **`oocq_t` 的其余栏位**（如建立者/异动者等）未在本程序出现，表全貌未查。
10. **`<测试环境>` 与 `<对照环境>` 的 `q_oocq002_<N>` 清单可能不同**：69（本体 1 + 变体 68）是 `<对照环境>` 的实测数字；`<测试环境>` 镜像无 `com/qry`，无法对照。
