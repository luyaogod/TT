> **状态：调研原始记录（未逐条复核）** —— 2026-12-11 由子代理从镜像源码提取，行数/行号/环境归属可能有偏差；正式结论以 01–06 与 FILE-INDEX 为准。azzi600/azzi650 的部分 `com/**` 行号取自 `<对照环境>` 镜像（环境代号仅为匿名称呼）。

# azzi920 错误讯息维护作业 — 事实清单

> 取证约定：`azzi920.4gl:NNNN` = 实际读到的行号（正文行，非 section 标记）；
> `cl_err.4gl:NNNN` / `cl_chk.4gl:NNNN` / `cl_trans.4gl:NNNN` / `top_global.inc:NNNN` 同理；
> 标签类事实给 42s 的键名（如 `lbl_gzze001`），控件类事实给 42f 的 XML 属性原文；
> 少量「DB 实测」标注的条目来自 `tt db sql --at <测试环境>@<ENT>` / `tt dict *` 查询，非源码行号。

---

## 1. 元信息

| 项 | 事实 | 证据 |
|---|---|---|
| 源文件 | `erp/azz/4gl/azzi920.4gl`，160,332 字节（脱敏后） | — |
| 行数 | 4,386 行（`Get-Content` 计数） | — |
| 模板/类型 | 由 a00 样板自动产生（Version:3）；非 freestyle | `azzi920.4gl:1`、`azzi920.4gl:2`、`azzi920.4gl:4` |
| 标准版次 | `SD版次:0028(2022-02-24 15:09:55), PR版次:0028(2024-03-05 15:20:59)` | `azzi920.4gl:5` |
| 客制版次 | `SD版次:0000(1900-01-01 00:00:00), PR版次:0000` → 本支无客制版 | `azzi920.4gl:6` |
| Build | `000981` | `azzi920.4gl:7` |
| Filename | `azzi920` | `azzi920.4gl:8` |
| Description 原文 | `#+ Description: 系統訊息維護作業` | `azzi920.4gl:9` |
| Creator / Modifier | `<工号>(2013-06-01 00:00:00)` / `<工号> -SD/PR- <工号>` | `azzi920.4gl:10`、`azzi920.4gl:11` |
| 用途（一句话） | 维护 `gzze_t`（系统信息表）里的错误讯息主档：讯息编号+语言别的双键资料，含建议处理方式、建议运行作业、讯息类型、强制开窗、归属行业别，并提供简繁自动互转与自动取号。 | `azzi920.4gl:9`、`azzi920.4gl:1371`、`azzi920.4gl:3770` |

头部异动注释里与本任务直接相关的三条原文：

- `#220223-00019#3 2022/02/24 By <工号> 扩大信息语句的字段长度(255->500),仅改动规格` — `azzi920.4gl:33`
- `#240305-00032#1 2024/03/05 By <工号> 修改客製環境修改時僅限ENU開頭的代碼，改為與新增時的判斷一致` — `azzi920.4gl:34`
- `#170906-00026#1 2017/09/06 By <人员> 增加簡繁檢核機制` — `azzi920.4gl:27`

---

## 2. 入口与画面

### 2.1 菜单 / 别名 / 程序号

| 项 | 事实 | 证据 |
|---|---|---|
| 作业编号 | `azzi920` | DB 实测 `tt dict prog azzi920`（作业编号=azzi920，作业名称=系统信息维护作业） |
| 程序编号 | `azzi920`，程序类别 `I`，模块 `AZZ`，客制注记 `s`（标准） | DB 实测 `tt dict prog azzi920` |
| 系统运行指令 | `$FGLRUN $AZZi/azzi920` | DB 实测 `tt dict prog azzi920` |
| 画面开窗 | 程式不写死 form 名，用 `cl_ap_formpath('azz',g_code)` 组路径 | `azzi920.4gl:242` |
| 背景作业分歧 | `IF g_bgjob = "Y"` 时不开画面（Service Call 段），否则开窗 | `azzi920.4gl:235`、`azzi920.4gl:239`、`azzi920.4gl:242` |
| 进入点顺序 | `cl_ap_init("azz","")` → `cl_ui_init()` → `azzi920_init()` → `azzi920_ui_dialog()` → `cl_ap_exitprogram("0")` | `azzi920.4gl:204`、`azzi920.4gl:246`、`azzi920.4gl:249`、`azzi920.4gl:252`、`azzi920.4gl:271` |
| 设计器侧入口 | 设计器主菜单「常用工具」→「错误讯息维护作业（azzi920）」 | `SpecDesignerMainWindow.xaml:410-411`（`menu_Tools`）、`:443-445`（`menu_azzi920`）；文案 `zh-cn.xaml:72`=`常用工具`、`zh-cn.xaml:76`=`错误讯息维护作业（azzi920）` |
| 设计器命令 | `MenuCommands.azzi920Command` → `Executedazzi920` → `ConnectionManager.RunProgram("azzi920")` | `MenuCommands.cs:1608-1630`（执行体在 1627-1630）；命令绑定 `SpecDesignerMainWindow.xaml.cs:448` |

### 2.2 画面 page 与控件清单

两个 page（`tt interface pages` 读 42f+42s）：`bpage_1` = 项目（11 个字段），`bpage_info` = 异动资讯（14 个字段）。

数组绑定（决定 page 上显示哪些字段）：page1 = `g_gzze_d` → `s_detail1.*`；page2 = `g_gzze1_info_d` → `s_detail1_info.*`。

- `azzi920.4gl:391`（`DISPLAY ARRAY g_gzze_d TO s_detail1.*`）
- `azzi920.4gl:437`（`DISPLAY ARRAY g_gzze1_info_d TO s_detail1_info.*`）

page1「项目」——这就是单头字段区（gzze001..gzze009 + gzzestus）：

| 控件/字段 | 42s 中文标签（逐字） | 42f 控件 | 变量 / 备注 |
|---|---|---|---|
| gzzestus | 有效 | CheckBox，`tag="cdfStatus" valueChecked="Y" valueUnchecked="N"`，`notNull="1" required="1"` | `gzze_t.gzzestus`；新增默认 `"Y"` |
| gzze001 | 信息编号 | ButtonEdit，`action="controlp" image="16/openwindow.png"`，`notNull="1"` | 双主键之一；按钮动作 = 自动取号 |
| gzze002 | 语言别 | ComboBox，`queryEditable="1"`，`notNull="1"` | 双主键之一；选项动态给 |
| gzze003 | 信息语句 | Edit，宽 30，`notNull="1"` | VARCHAR(500) |
| gzze004 | 建议处理方式 | Edit，宽 30 | VARCHAR(500) |
| gzze005 | 建议运行作业 | ButtonEdit，`action="controlp"` | 开窗 `q_gzzz001_1`；可填 `:EXEPROG` |
| gzze005_desc | 作业名称 | Edit，`sqlTabName="formonly" noEntry="1"`（纯显示） | 由 `gzzal_t.gzzal003` 带出 |
| gzze006 | 程序人员详细消息 | TextEdit，`height="2" wantReturns="1"` | VARCHAR(500) |
| gzze007 | 信息类型 | ComboBox，`notNull="1"` | 选项来自 SCC 106 |
| gzze008 | 强制开窗 | CheckBox，`valueChecked="Y" valueUnchecked="N"`，`notNull="1"` | 默认 `"N"` |
| gzze009 | 归属行业别 | ComboBox，**`hidden="1"`（画面隐藏）** | 由检核函数自动写入，非人工输入 |

标签证据：42s 键 `lbl_acti`/`lbl_gzze001`…`lbl_gzze009`/`lbl_gzzal003`；控件证据：42f 的 `TableColumn` 属性原文。

page2「异动资讯」——只读的异动/归属资讯：

| 控件/字段 | 42s 中文标签 | 备注 |
|---|---|---|
| gzze001_s_detail1_info / gzze002_s_detail1_info | 信息编号 / 语言别 | page2 用同名键值（`azzi920.4gl:3077-3078` 把 key 填到每页） |
| gzzemodid / gzzemodid_desc | 最近更改者 / 全名 | `ooag_t.ooag011` |
| gzzemoddt | 最近更改日期 | |
| gzzeownid / gzzeownid_desc | 资料所有者 / 全名 | `ooag_t.ooag011` |
| gzzeowndp / gzzeowndp_desc | 资料所有部门 / 部门名 | `ooefl_t.ooefl003` |
| gzzecrtid / gzzecrtid_desc | 资料录入者 / 全名 | `ooag_t.ooag011` |
| gzzecrtdp / gzzecrtdp_desc | 资料录入部门 / 说明(简称) | `ooefl_t.ooefl003` |
| gzzecrtdt | 资料录入日期 | |
| idx / cnt | 第 / 项(共 | 全域 formonly 标签（不属于任何 page），`DISPLAY g_detail_idx TO FORMONLY.idx` |

- 全名/部门名的 join 依据：`azzi920.4gl:2966`、`azzi920.4gl:2969`（`ooag_t`/`ooefl_t`）
- 页码显示：`azzi920.4gl:3116-3117`、`azzi920.4gl:3674-3675`、`azzi920.4gl:3686-3687`

### 2.3 按钮 / 页签（ACTION）

页签 = 上述两个 `DISPLAY ARRAY`；按钮即 DIALOG 的 ON ACTION：

| 按钮动作 | 事实 | 证据 |
|---|---|---|
| insert（新增） | 走 `azzi920_insert()` | `azzi920.4gl:523-531` |
| modify / modify_detail（修改） | 都走 `azzi920_modify()`；`modify_detail` 先记 `g_aw = g_curr_diag.getCurrentItem()` | `azzi920.4gl:552-563`、`azzi920.4gl:569-580` |
| delete（删除） | 走 `azzi920_delete()`；不呼叫 `cl_auth_chk_act()`，改记 `cl_log_act(g_action_choice,TRUE)` | `azzi920.4gl:507-513` |
| query（查询） | `CONSTRUCT g_wc2 ON <18 个字段>` + QBE | `azzi920.4gl:614-628`、`azzi920.4gl:788-791` |
| trans_zh_cn_lang（简繁自动补） | 只在 INPUT 段出现，`azzi920_trans_zh_cn_lang()`，成功/失败决定 `s_transaction_end` | `azzi920.4gl:1495-1508` |
| `<人员>_query`（源码函数名已脱敏） | 特殊查询按钮，仅 `DGENV='s'` 且 `ZONE='<DEV_ZONE>'` 才显示 | `azzi920.4gl:498-500`、`azzi920.4gl:537-546` |
| exporttoexcel / output / quickprint | 模板产出，本支无 add-point 实作 | `azzi920.4gl:586-608`、`azzi920.4gl:634-688` |
| related_document / agendum / followup | 相关文件 / 用户总览 / 跟催 | `azzi920.4gl:705-727` |
| accept / cancel | `ACCEPT DIALOG` / `INT_FLAG=TRUE` + `EXIT DIALOG` | `azzi920.4gl:2673-2684` |
| 共用选单/交谈指令 | `main_menu_exit_dialog.4gl`、`relating_action.4gl`、`common_action.4gl`（三个 include） | `azzi920.4gl:737-740`、`azzi920.4gl:1330`、`azzi920.4gl:2695` |

页签/画面切换动作 `ui_change` 被主动隐藏：`azzi920.4gl:312`。

---

## 3. 数据表与关键字段

四张表在本支程序中的角色（表说明取自 `tt dict r.t`）：

| 表 | 表说明 | 在本支程序里的角色 | 证据 |
|---|---|---|---|
| `gzze_t` | 系统信息表 | 唯一被维护的主档。所有 SELECT/INSERT/UPDATE/DELETE 都打在这张表；双主键 `gzze001+gzze002` | `azzi920.4gl:221`（FOR UPDATE SQL）、`azzi920.4gl:1833-1836`（DELETE）、`azzi920.4gl:2455-2460`（UPDATE）、`azzi920.4gl:3391-3398`（INSERT）；PK 字典 `tt dict r.t gzze_t --full`（`gzze_pk` = gzze001,gzze002） |
| `gzzj_t` | 模块编号明细表 | 两处用途：①`cl_chk_module` 判断「前缀是否为已登记模组」；②前缀首字为 `b` 时，用 `gzzj003`（归属模块编号）的第 2-3 码当归属行业别 | `azzi920.4gl:3990-3994`；`cl_chk.4gl:481` |
| `gzsz_t` | 参数设置主表 | 只用在 `<人员>_query()`：取参数 `E-SYS-0001` 的 `gzsz008` 当单身最大显示笔数，查完再还原 `g_max_rec` | `azzi920.4gl:4283-4285`、`azzi920.4gl:4289` |
| `gzzal_t` | 程序名称多语言记录表 | 提供 `gzze005_desc`（作业名称）：输入时即时查、查询时 LEFT JOIN | `azzi920.4gl:2174-2176`、`azzi920.4gl:2965` |

`gzze001`–`gzze009` 逐个字段（中文名 = 42s 标签，语义 = 4gl 引用）：

| 字段 | 中文名 | 数据类型/必填 | 语义（源码依据） |
|---|---|---|---|
| gzze001 | 信息编号 | VARCHAR(10)，PK，必填 | 错误讯息代码本体；命名规则的全部检核都在这个字段上（`azzi920.4gl:3770-4037`）；可点按钮自动取号（`azzi920.4gl:2311-2315`） |
| gzze002 | 语言别 | VARCHAR(6)，PK，必填 | 与 gzze001 组成双主键；中文（zh_TW/zh_CN）会触发简繁互转与重复语句比对（`azzi920.4gl:1691`、`azzi920.4gl:2051`、`azzi920.4gl:4326`） |
| gzze003 | 信息语句 | VARCHAR(500)，必填 | 使用者看到的讯息本文；`cl_err()` 以 `g_errparam.code`+语言别查它（`cl_err.4gl:585-586`）；内含 `%1..%19` 占位符（`cl_err.4gl:660-664`、`1404-1425`） |
| gzze004 | 建议处理方式 | VARCHAR(500) | 第二段说明；`cl_getmsg_gen()` 会把它拼在讯息后面（`cl_getmsg.4gl:154-157`）；同样支援 `%n` 替换（`cl_err.4gl:662`） |
| gzze005 | 建议运行作业 | VARCHAR(40) | 建议执行的作业编号；开窗 `q_gzzz001_1`（`azzi920.4gl:2359`）；值等于 `:EXEPROG` 时代表「由程序指定」（`azzi920.4gl:2151`、`cl_err.4gl:931-935`） |
| gzze005_desc | 作业名称 | formonly CHAR，noEntry | 由 `gzzal_t.gzzal003` 带出，仅画面显示（`azzi920.4gl:2175`） |
| gzze006 | 程序人员详细消息 | VARCHAR(500) | 给 MIS/程序看的进阶讯息；弹窗里独立显示且为空时隐藏（`cl_err.4gl:895-900`）；`g_errparam.extend` 会被并入这里（`cl_err.4gl:712`） |
| gzze007 | 信息类型 | VARCHAR(1)，必填 | 0=警告 / 1=错误 / 2=资讯（SCC 106）；决定弹窗标题与图示（`azzi920.4gl:306`、`cl_err.4gl:654-658`、`cl_err.4gl:851-858`）；程式未指定 type 时以本栏为准 |
| gzze008 | 强制开窗 | VARCHAR(1)，必填 | `Y` 时无条件开窗，覆盖调用端 `g_errparam.popup=FALSE`（`cl_err.4gl:675-677`）；新增默认 `N`（`azzi920.4gl:1624`） |
| gzze009 | 归属行业别 | VARCHAR(80) | 画面隐藏，由检核函数自动写 `sd` / 行业码 / `gzzj003[2,3]`（`azzi920.4gl:3849`、`3861`、`3876`、`3886`、`3891`、`3964`、`3983`、`3994`、`3996`） |
| gzzestus | 有效 | VARCHAR(10)，必填 | 启用/停用旗标；新增默认 `Y`（`azzi920.4gl:1622`） |

---

## 4. 新建一笔消息的完整流程（按源码动作顺序）

| # | 动作 | 函数 / 语句 | 证据 |
|---|---|---|---|
| 1 | 按「新增」 | `ON ACTION insert` → 权限 `cl_auth_chk_act("insert")` → `azzi920_insert()` | `azzi920.4gl:523-531` |
| 2 | 进入新增态 | `LET g_insert = 'Y'` 后直接转呼叫 `azzi920_modify()`（新增与修改共用同一段 INPUT） | `azzi920.4gl:1387-1388` |
| 3 | 前置防护 | `g_action_choice="modify"` 且阵列空 → `std-00003`（本操作必须先查询出资料） | `azzi920.4gl:1446-1455` |
| 4 | 开 INPUT 画面 | `DIALOG` + `INPUT ARRAY g_gzze_d FROM s_detail1.*`，INSERT/APPEND/DELETE ROW 由 `cl_auth_detail_input()` 决定 | `azzi920.4gl:1463-1464`、`azzi920.4gl:1482-1489` |
| 5 | 定位到新行 | `BEFORE INPUT`：`g_insert='Y'` → `FGL_SET_ARR_CURR(g_gzze_d.getLength()+1)`，随即把 `g_insert` 设回 `N` | `azzi920.4gl:1517-1520` |
| 6 | 刷单身 | `azzi920_b_fill(g_wc2)`（新增动作在 2948-2950 会直接 RETURN 不刷新） | `azzi920.4gl:1522`、`azzi920.4gl:2948-2950` |
| 7 | 进新行初始化 | `BEFORE INSERT`：`azzi920_idx_chk()`、`INITIALIZE g_gzze_d[l_ac].* TO NULL` | `azzi920.4gl:1601-1606` |
| 8 | 公用栏位给值 | `gzzeownid=g_user`、`gzzeowndp=g_dept`、`gzzecrtid=g_user`、`gzzecrtdp=g_dept`、`gzzecrtdt=cl_get_current()`、`gzzemodid=g_user`、`gzzemoddt=cl_get_current()` | `azzi920.4gl:1610-1616` |
| 9 | 默认值 | `gzzestus="Y"`、`gzze007="1"`（错误）、`gzze008="N"` | `azzi920.4gl:1617-1624` |
| 10 | 备份/开栏位 | `g_gzze_d_t`/`g_gzze_d_o` 备份；`azzi920_set_entry_b('a')`、`azzi920_set_no_entry_b('a')` | `azzi920.4gl:1629-1630`、`azzi920.4gl:1644-1645` |
| 11 | 输入 gzze001（取号） | 点按钮 → `ON ACTION controlp INFIELD gzze001` → `azzi920_get_serial_num(g_gzze_d[l_ac].gzze001) RETURNING ...` | `azzi920.4gl:2311-2315` |
| 12 | 检核 gzze001 | `ap_chk_notDup(... 'std-00004')` 重复键 → `azzi920_check_gzze001_2()`（环境开头字母）→ `azzi920_check_gzze001()`（命名规则）；修改态再跑 `azzi920_check_gzze001_3()` | `azzi920.4gl:1944-1950`、`1954`、`1965`、`1981-1992` |
| 13 | 检核 gzze002 | `AFTER FIELD gzze002` 再跑一次 `ap_chk_notDup`（双主键重复检查） | `azzi920.4gl:2014-2024` |
| 14 | 检核 gzze003 | ①简体/繁体语系下查「同语系是否已有相同语句」→ `azz-00372`（列出占用的 gzze001(语言别)）；②`cl_chk_tworcn()` 检查字符是否落在该语系范围；③`azzi920_data_trans()` 试转另一语系，若命中禁用字词（`g_err_code.code='lib-00623'`）则弹窗并停在本栏 | `azzi920.4gl:2051-2081`、`2084-2089`、`2092-2100` |
| 15 | 检核 gzze004 | `cl_chk_tworcn()` 同规则检核 | `azzi920.4gl:2122-2133` |
| 16 | 检核 gzze005 | 值 ≠ `:EXEPROG` 时：组 `g_chkparam.arg1` + `g_chkparam.err_str[1]="aoo-00120:sub-01302|azzi910|<作业名>|:EXEPROGazzi910"`，跑 `cl_chk_exist("v_gzzz001")`，失败 `NEXT FIELD CURRENT`；之后无论是否 EXEPROG 都查 `gzzal_t` 带出 `gzze005_desc` | `azzi920.4gl:2150-2176` |
| 17 | 检核 gzze006/007/008/009 | 无额外检核（`AFTER FIELD` 段只剩 add-point 空壳）；gzze009 的值由步骤 12 自动写入 | `azzi920.4gl:2211-2216`、`2235-2273`、`2284-2288` |
| 18 | 存盘前防重 | `AFTER INSERT`：`SELECT COUNT(1) FROM gzze_t WHERE gzze001=? AND gzze002=?` | `azzi920.4gl:1671-1675` |
| 19 | 写主档 | `azzi920_insert_b('gzze_t',gs_keys,"'1'")` → 内部 `INSERT INTO gzze_t (...)`，写库前用 `cl_auth_belong_data()` 重算 owner/dept | `azzi920.4gl:1686`、`azzi920.4gl:3387-3398` |
| 20 | 简繁自动补一笔 | 若语言别是 `zh_TW`/`zh_CN`：`azzi920_data_trans()` 试转另一中文语系；成功则 `insertElement` 后 `azzi920_insert_b` 再插一笔（同一次交易） | `azzi920.4gl:1691-1706` |
| 21 | 禁用字词回滚 | `g_err_code.code='lib-00623'` → `g_errparam.popup=TRUE` + `s_transaction_end('N','0')` + `CANCEL INSERT` | `azzi920.4gl:1709-1714` |
| 22 | 重复键回滚 | 步骤 18 命中 → `std-00006`（输入的资料已存在）+ `CANCEL INSERT` | `azzi920.4gl:1720-1729` |
| 23 | SQL 错误 | `g_errparam.extend="gzze_t:",SQLERRMESSAGE`，`code=SQLCA.SQLCODE` + `CANCEL INSERT` | `azzi920.4gl:1732-1739` |
| 24 | Commit | `s_transaction_end('Y','0')`，`g_detail_cnt + 1` | `azzi920.4gl:1768`、`1770` |
| 25 | 把新键并入查询条件 | 组 `(gzze001='..' AND gzze002='..')` 追加到 `g_wc2`（已存在则不重复加） | `azzi920.4gl:1773-1782` |
| 26 | 收行 | `AFTER ROW`：`azzi920_unlock_b("gzze_t")` + `s_transaction_end('Y','0')` | `azzi920.4gl:2538-2558` |
| 27 | 异动资讯 | page2 显示 `gzzemodid/gzzemoddt/gzzeownid/...`；新增**不**写 `cl_log_modified_record`（修改 2498、删除 1865/2842 才写） | `azzi920.4gl:437`、`2496-2501`、`1864-1869`、`2841-2845` |
| 28 | 结束 | `ON ACTION accept` → `ACCEPT DIALOG`；若 `l_cmd='a'` 且取消/无编号 → 仅从阵列 `deleteElement` | `azzi920.4gl:2673-2674`、`2700-2709` |

---

## 5. 编号规则（重点）：`azzi920_check_gzze001()` 全分支

函数头注释已写明规则总纲（原文）：

- `欄位格式: 分類碼-NNNNN  分類碼為3碼英文或不存在  NNNNN 為數值  (特殊案例: !/fetch)` — `azzi920.4gl:3762`
- `樹狀的錯誤訊息開放規則 tree-xxx (xxx為流水號, 000~999)` — `azzi920.4gl:3764`
- `Db error 純數字 ex. -100 / -1001 / -9936` — `azzi920.4gl:3765`
- `標準錯誤訊息 std-NNNNN`、`模組錯誤訊息 mod-NNNNN ex. lib-00001 / lib-123 / sub-00002 / cwss-00001` — `azzi920.4gl:3766-3767`
- `行業程式內的訊息，行業代碼-NNNNNN 如 ph-000001 或 ic-000002 (兩碼)` — `azzi920.4gl:3768`

前置处理：清除 `g_errno`、取 `gzze001` 去空白、最后 `toLowerCase()`（**所有判断都在小写后进行**）。

- `azzi920.4gl:3783-3785`、`azzi920.4gl:3827`

### 5.1 分支表

| # | 分支条件 | 结果 / 错误码 | 证据 |
|---|---|---|---|
| A1 | `DGENV="s"` 且 `TOPIND` 为空或 `="sd"` | 不做行业检查，继续往下 | `azzi920.4gl:3788-3797` |
| A2 | `DGENV="s"` 且 `TOPIND` 非空非 `sd`（行业环境）：取 `-` 前字串查 `gzoi_t`，**查不到（不是行业码）** | 设 `g_errno="azz-00378"`，`replace[1]=整个编号`、`replace[2]=TOPIND`，且 `g_argv[1]<>"debug"` 时直接 `RETURN`（不写 gzze009） | `azzi920.4gl:3801-3818` |
| B1 | `cl_chk_num(ls_str,"N")` 为真 = 全部数字 | `li_status=1` | `azzi920.4gl:3829-3833` |
| B2 | 全部数字但首字不是 `-` | `li_status=-1` → 最终报 `azz-00041`（标准）/`azz-00284`（客制） | `azzi920.4gl:3835-3840`、`4017-4023` |
| B3 | 首字是 `-` + 后面全数字（如 `-264`） | 通过，**不写 gzze009**（`li_status` 仍为 1，进不了 3843 的 `LI_STATUS = 0` 段） | `azzi920.4gl:3835-3843`；`cl_chk.4gl:344-345`（`-` 被视为合法字符，故 `"-264"` 判为纯数字） |
| C1 | `LI_STATUS=0` 且首字 `-`、`-` 后非纯数字 | `li_status=-1` | `azzi920.4gl:3845-3853` |
| C2 | 前 4 码 `tree`：`tree-` 后流水号长度须为 3（`>=4` 或 `<3` 都不合格） | 合格 → `gzze009="sd"` 并 `RETURN`；不合格 → `-4` | `azzi920.4gl:3854-3867` |
| C3 | 前 4 码 `apse`：`apse-` 后流水号长度须为 4（`>4` 或 `<=3` 不合格） | 合格 → `gzze009="sd"` 并 `RETURN`；不合格 → `-4` | `azzi920.4gl:3869-3882` |
| C4 | 全字串等于 `fetch` | `gzze009="sd"` 并 `RETURN` | `azzi920.4gl:3884-3887` |
| C5 | 首字是 `!`（`ASCII(33)`） | `gzze009="sd"` 并 `RETURN` | `azzi920.4gl:3889-3892` |
| D1 | 其他：必须满足 `分类码`(纯英文字母) + `-` + 纯数字，否则 `-1` | `cl_chk_num(ls_cls_code,"L")` + `ls_dash="-"` + `cl_chk_num(ls_num,"N")` | `azzi920.4gl:3901-3908`、`4006-4008` |
| D2 | `cl_chk_module(UPSHIFT(前缀))` 为真 = **不是**登记模组：前缀是 `std` 或 `tsd` | `li_status=1`（继续查后缀 5 码） | `azzi920.4gl:3911-3914` |
| D3 | 不是模组、也不是 std/tsd：`cl_chk_industry(前缀)` 为真 = **不是**行业 → 长度 3 → `-2`（azz-00305）；长度非 2 非 3（<2 或 >3）→ `-1`；长度 2 → `-3`（azz-00304） | `azzi920.4gl:3918-3929`、`4024-4028` |
| D4 | 是行业（`gzoi_t` 有登记）：前缀长度 `>=3` → `-3`；否则（2 码）后缀必须 5 码，否则 `-3` | `azzi920.4gl:3930-3937`、`3966-3968` |
| D5 | 是行业且后缀 5 码：前缀 `= "sd"` | `g_errno="azz-00179"`（sd属于标准行业）并 `RETURN` | `azzi920.4gl:3940-3948` |
| D6 | 是行业且后缀 5 码：`cl_chk_in_industry(前缀)` 为假（不在本区行业） | `g_errno="azz-00378"`、`replace[1]=前缀`、`replace[2]=TOPIND` 并 `RETURN` | `azzi920.4gl:3949-3962` |
| D7 | 是行业且通过上述 | `gzze009 = 前缀`（行业码）并 `RETURN` | `azzi920.4gl:3964-3965` |
| D8 | 是登记模组（`cl_chk_module` 为假） | `li_status=1`，继续 | `azzi920.4gl:3972-3973` |
| D9 | 后缀检查：前缀属 `lib` / `sub` / `qry` / `clib` / `csub` / `cqry` | **不要求 5 码**，`gzze009="sd"` 并 `RETURN`（这就是 `lib-423` 合法的原因） | `azzi920.4gl:3980-3984` |
| D10 | 其他前缀：后缀必须正好 5 码，否则 `-1` | `azzi920.4gl:3986`、`4002` |
| D11 | 后缀 5 码且前缀首字 `b`（b* 模组）：`SELECT gzzj003 FROM gzzj_t WHERE gzzj001=前缀`，`gzze009 = DOWNSHIFT(gzzj003[2,3])` | `azzi920.4gl:3989-3994` |
| D12 | 后缀 5 码且前缀首字非 `b` | `gzze009="sd"` | `azzi920.4gl:3995-3996` |

### 5.2 错误码映射（`li_status<0` 时）

| li_status | 错误码 | 说明文字（DB 实测 `tt dict msg`，zh_CN） | 证据 |
|---|---|---|---|
| -1 | `azz-00041`（`DGENV="s"`） | 分类码-NNNNN分类码为3码英文或不存在，NNNNN为数值(特殊案例:!) | `azzi920.4gl:4015-4019` |
| -1 | `azz-00284`（客制环境） | 分类码-NNNNN 分类码为3码英文或4码英文(clib、csub、cqry、cwss) | `azzi920.4gl:4020-4022` |
| -2 | `azz-00305` | 错误信息编号前三码要符合模块编号 | `azzi920.4gl:4024-4025` |
| -3 | `azz-00304` | 不符合行业专用错误信息命名原则 | `azzi920.4gl:4027-4028` |
| -4 | `azz-00235` | 树状的错误讯息开头tree-xxx(xxx为流水号000-999) | `azzi920.4gl:4030-4031` |
| （独立） | `azz-00179` | sd属于标准行业（建议处理：请确认） | `azzi920.4gl:3940-3948` |
| （独立） | `azz-00378` | 设置的行业编号为 %1, 不可以使用在本区 (本区只准许开发 %2 行业) | `azzi920.4gl:3809-3813`、`3953-3957` |

收尾：只设 `g_errparam.code` 与 `extend=""`，**不在此函数内 `cl_err()`**，弹窗由调用端负责（`azzi920.4gl:4034-4035` + `1966-1968`）。

### 5.3 DGENV=s / c 差异汇总

| 差异点 | DGENV="s"（标准/产中） | DGENV="c"（客制/客户家） | 证据 |
|---|---|---|---|
| 命名错误码文字 | `azz-00041` | `azz-00284` | `azzi920.4gl:4017-4023` |
| 编号开头字母 | 不允许 `c` 开头 → `azz-00071` | 必须是 `c` 开头，否则 `azz-00198`（例外：帐号 `topapp` 且 `tsd-` 开头，或 `e` 开头） | `azzi920.4gl:4133-4142` |
| 修改/删除保护 | 客制码不可改删 → `azz-00286` | 标准码不可改删 → `azz-00285` | `azzi920.4gl:4182-4192` |
| 自动取号 | 可用 | 模块为 `std` 时直接回传空字串（不取号） | `azzi920.4gl:4228-4230` |
| 行业检查开关 | 启用（TOPIND 非 sd 时） | 整段不进入（`IF DGENV="s"`） | `azzi920.4gl:3790` |

### 5.4 DB 实测（非源码证据，用于佐证分支效果）

- `gzze001` 形如 `-100` / `-1000` / `-10000` 的记录，`gzze009` 为 NULL（符合 5.1 的 B3：通过但不写 gzze009）。
- `tree-001..003` 的 `gzze009` 为 NULL（历史资料；现行走 C2 会写 `sd`）。
- `gzze009` 分布：`sd` 34123 笔、NULL 26927 笔、`wf` 561 笔。
- `gzoi_t`（行业）本环境只有 4 笔：`sd`=標準行業、`wf`=IC行業、`ic`=ic設計業、`ph`=製藥業。`sd` 本身是登记行业，这正是 D5 要特别挡 `sd` 的原因。
- `gzzj_t` 本环境无 `b%` 开头记录，故 D11（b* 查 `gzzj_t`）在本环境查不到值，`gzze009` 会写入 NULL（`DOWNSHIFT(NULL)`）。

---

## 6. 其它校验 / 副作用

| 函数 | 事实 | 证据 |
|---|---|---|
| `azzi920_check_gzze001_2(p_gzze001)` | 只看起来编号的**第一个字符**：`DGENV="s"` + `c` → `azz-00071`；`DGENV="c"` + 非 `c` → 除非（帐号 `topapp` 且 `tsd-` 开头）或（`e` 开头），否则 `azz-00198`。开头注释原文：`在產中不能打c開頭的訊息代碼；在客戶家一定得打c開頭的訊息代碼` | `azzi920.4gl:4110-4111`、`4120-4145` |
| `azzi920_check_gzze001_3(pc_gzze001_old)` | 用**旧编号**（`g_gzze_d_t.gzze001`）查 `gzze_t` 是否存在；存在则判断是否客制码（首字 `c`/`d`/`e` 或 `tsd-` 前缀）→ `DGENV="s"` 且客制码 → `azz-00286`；非 `s` 且标准码 → `azz-00285` | `azzi920.4gl:4147-4194` |
| `azzi920_get_serial_num(ps_module)` | ①入参长度 < 3 → `azz-01190`（请输入正确的分类码，popup=TRUE）并回传空；②取前 3 码当模块；③`DGENV="c"` 且模块 `std` → 回传空；④`SELECT MAX(SUBSTR(gzze001, INSTR(gzze001,'-',1,1)+1)) + 1 FROM gzze_t WHERE gzze001 LIKE '模块%' AND 该后缀长度 > 4`（**不区分语言别**）；⑤取不到 → `azz-01190`；⑥左补 `0`：`FOR li_cnt = 长度 TO 4` → 结果固定为 5 码数字；⑦回传 `模块 + "-" + 5 码` | `azzi920.4gl:4196-4260`（补 0 在 4252-4254，重组在 4257） |
| `azzi920_trans_zh_cn_lang()` | 按钮「简繁自动补」：先 `s_transaction_chk('Y','1')`；`gzze_t` 无 `zh_TW` 资料 → `-100`；否则 `cl_progress_bar(count)` + 逐笔 `zh_TW`，`zh_CN` 不存在就插入一笔（`gzzestus="Y"`），`gzze003/004/006` 用 `cl_trans_code_tw_cn("zh_CN",...)` 转；已存在则跳过 | `azzi920.4gl:4039-4108`（判定 4085-4089，插入 4104） |
| `azzi920_data_trans(l_gzze_d_org)` | 新增时的简繁自动补逻辑：非中文语系 → 不转；目标语系已有该编号 → 不插；把 `gzze003/004/006` 逐栏转码；**源栏有值但转出来是 NULL → 视为错误**（`li_trans_insert=FALSE`）；三栏全 NULL 也不插 | `azzi920.4gl:4304-4382`（4350-4352、4357-4359、4364-4366、4367-4372） |
| `azzi920_idx_chk()` | 依 `g_current_page` 取当前行，夹在 1..阵列长度 内，`DISPLAY` 到 `FORMONLY.idx` / `FORMONLY.cnt`（页签同步用） | `azzi920.4gl:3649-3695` |
| `azzi920_modify_detail_chk(ps_record)` | 依 SR 名称回传该 page 的「第一个栏位」：`s_detail1` → `gzzestus`；`s_detail1_info` → `gzze001_2` | `azzi920.4gl:3586-3620` |
| `azzi920_lock_b(ps_table)` / `azzi920_unlock_b` | 只锁自己这张表（`ls_group="gzze_t"`），`OPEN azzi920_bcl USING gzze001,gzze002`（对应 221 的 `FOR UPDATE` SQL）；unlock = `CLOSE azzi920_bcl` | `azzi920.4gl:3529-3544`、`3570-3573` |
| `azzi920_insert_b/update_b/delete_b` | 单表连动骨架：INSERT 写 17 栏（含 owner/dept 由 `cl_auth_belong_data` 重算）；UPDATE 只在 key 变动时才连动（key 没变直接 RETURN）；DELETE 只在 `ps_table<>'gzze_t'` 时才删 | `azzi920.4gl:3387-3398`、`3444-3456`、`3460-3472`、`3312-3334` |
| `azzi920_set_entry_b / set_no_entry_b` | `'a'` 全开栏位；`'u'` 且 `g_chkey='N'` 全关栏位（`azzi850` 使用者身分另由 `g_no_entry` 控制） | `azzi920.4gl:3180-3189`、`3210-3219` |
| `azzi920_show_ownid_msg()` | 修改/明细修改时先丢 `lib-00419`（【提醒】仅会列出符合权限的资料！，`popup=FALSE`） | `azzi920.4gl:3636-3642` |
| `azzi920_b_fill(p_wc2)` | 查询主体：`g_wc2<>" 1=1"` 时视为有带条件（如 `r.r azzi920 'azz-00001'`）；`g_action_choice='insert'` 直接 RETURN；SQL 带 4 个 LEFT JOIN（`gzzal_t`/`ooag_t`×3/`ooefl_t`）、`cl_sql_add_filter("gzze_t")`、`cl_sql_add_mask()`、`ORDER BY t0.gzze001,t0.gzze002`；修改/明细修改/新增时才依权限加 `gzzeowndp`/`gzzeownid` 条件；超过 `g_max_rec` → `9035` | `azzi920.4gl:2937-2945`、`2948-2950`、`2962-2971`、`2986-2999`、`3008-3016`、`3049-3061` |
| `azzi920_set_pk_array()` | 把 `gzze001`/`gzze002` 塞进 `g_pk_array`（供 `cl_user_overview` / `cl_doc` 等公用功能定位资料） | `azzi920.4gl:3723-3737` |
| `azzi920_detail_show()` | 空壳（本支无 reference 取值实作） | `azzi920.4gl:3126-3165` |
| `azzi920_default_search()` | 吃 `g_argv[01]`/`g_argv[02]` 当作 `gzze001`/`gzze002` 条件；`g_default_wc` 优先；都没有才用 `cl_qbe_get_default_qryplan()`，最后回落 `" 1=1"` | `azzi920.4gl:3246-3275`、`3283-3286` |
| 遮蔽（mask） | `azzi920_gzze_t_mask()` / `azzi920_gzze_t_mask_restore()` 来自 `&include "erp/azz/azzi920_mask.4gl"`（该档不在本环境镜像） | `azzi920.4gl:3701`、`1572`、`2453`、`2511`、`3095`、`3102` |
| 修改历程 | 修改/删除写 `cl_log_modified_record`（JSON 前后值），新增不写 | `azzi920.4gl:2496-2501`、`1864-1869`、`2841-2845` |
| 相关文件 | 删除时 `cl_doc_remove()`；`related_document` 按钮 `cl_doc()` | `azzi920.4gl:1886`、`2892`、`711` |
| 权限 | 删除前 `cl_auth_chk_act_permission("delete")`（有 `gzzeownid` 才检查）；新增/删除 ROW 由 `cl_auth_detail_input` 决定；query/insert/output 等由 `cl_auth_chk_act` 决定 | `azzi920.4gl:1822`、`2783`、`1463-1464`、`525`、`616` |
| 交易/中断 | 每行 `s_transaction_begin`→`s_transaction_end`；`INT_FLAG` 中断统一丢 `9001`（`popup=FALSE`）；锁定时丢 `-263` 并还原旧值 | `azzi920.4gl:1543`、`1661-1668`、`2405-2430`、`2540-2548`、`2557` |

---

## 7. 讯息类型与状态

| 项目 | 事实 | 证据 |
|---|---|---|
| gzze007 取值来源 | `CALL cl_set_combo_scc('gzze007','106')` → SCC **106**（名称：错误消息类别） | `azzi920.4gl:306`；`tt dict scc 106` 实测：`0`=警告、`1`=错误、`2`=资讯 |
| gzze007 默认值 | 新增时预设 `"1"`（错误） | `azzi920.4gl:1623` |
| gzze007 的作用 | 决定弹窗标题与图示；程式未设 `g_errparam.type` 时以本栏为准 | `cl_err.4gl:654-658`、`851-858`（`WHERE gzcb001='106'`） |
| gzzestus 启用/停用 | CheckBox「有效」，42f：`valueChecked="Y" valueUnchecked="N"`，`tag="cdfStatus"`；新增默认 `"Y"` | 42f `TableColumn gzze_t.gzzestus`；`azzi920.4gl:1622` |
| 停用的实际影响 | `cl_err()` 取讯息时 SQL 只有 `gzze001=? AND gzze002=?`，**不过滤 gzzestus**；`azzi920_b_fill()` 的 WHERE 也只有 `1=1 AND (p_wc2)` | `cl_err.4gl:585-586`、`azzi920.4gl:2971` |
| gzzestus 实测分布（DB） | `Y` 60265 笔、`N` 1342 笔、NULL 4 笔 | DB 实测 |
| gzze008 强制开窗 | `Y` 时，`cl_err()` 无条件把 `g_errparam.popup` 改成 `TRUE`（「若訊息設定要求開窗，則不論作業指定甚麼popup的值，都必須開窗」）；背景作业则一律 `FALSE` | `cl_err.4gl:670-678` |
| gzze005 = `:EXEPROG` 约定（42s 说明原文） | `当建议运行作业设置为":EXEPROG"时,可由程序设置g_errparam.exeprog建议运行作业。`（键 `lbl_memo`，引号为半角 `"`，逗号为半角） | 42s `lbl_memo` |
| `:EXEPROG` 在源码里的处理位置 1 | 维护端：`AFTER FIELD gzze005` 判断 `gzze005 != ":EXEPROG"` 才做存在性检核；`= ":EXEPROG"` 时直接跳过，仅去带出 `gzze005_desc` | `azzi920.4gl:2150-2151`、`2170-2176` |
| `:EXEPROG` 在源码里的处理位置 2 | 消费端：`cl_err()` 的「建议执行」按钮 `CASE WHEN lc_gzze.gzze005 = ":EXEPROG" THEN la_param.prog = l_exeprog`，否则用 `gzze005` | `cl_err.4gl:928-935`、`868` |
| 数据层实例（DB 实测） | 讯息 `sub-01302` 的建议作业栏就是 `:EXEPROG`；其 `%1%2` 由调用端给（如 `replace[1]='azzi910'`、`replace[2]=cl_get_progname(...)`，并同时设 `exeprog`） | `tt dict msg sub-01302`；`aloq210.4gl:3342-3345` |

---

## 8. 在 4GL 代码里怎么用

### 8.1 `g_errparam` 结构（全域，定义在 `erp/cfg/top_global.inc`，非 `com/cfg`）

| 栏位 | 类型 | 说明（注释原文） | 证据 |
|---|---|---|---|
| code | LIKE `gzze_t.gzze001` | 錯誤訊息編碼 | `top_global.inc:92` |
| extend | STRING | 出現在開頭的延伸訊息字串 | `top_global.inc:93` |
| popup | BOOLEAN | 開窗否（azzi920強制開窗時無作用） | `top_global.inc:94` |
| type | LIKE `gzze_t.gzze007` | 訊息類型 0:警告, 1:錯誤, 2:資訊（可不設, 依照azzi920預設值) | `top_global.inc:95` |
| replace | DYNAMIC ARRAY OF STRING | 替換錯誤訊息及建議處理方式中的 % 變數 | `top_global.inc:96` |
| columns / values | DYNAMIC ARRAY OF STRING | 欄位清單 / 欄位值清單 | `top_global.inc:97`、`100` |
| coll_vals | DYNAMIC ARRAY OF STRING | 匯總訊息額外欄位 - 值 | `top_global.inc:101` |
| sqlerr | LIKE `type_t.num5` | `SQLCA.SQLERRD[2]` 或 `SQLCA.SQLCODE`（0 則不顯示） | `top_global.inc:102` |
| exeprog | LIKE `type_t.chr20` | 建議執行作業編號 | `top_global.inc:103` |
| param | STRING | JSON格式的參數 | `top_global.inc:104` |

azzi920 自己也重抄了一份同名 `GLOBALS g_err_code`（给禁用字词回传用），与 `cl_trans.4gl` 的 `GLOBALS` 同构：`azzi920.4gl:67-81`、`cl_trans.4gl:87-104`。

### 8.2 `cl_err()` 的调用生命周期（`cl_err.4gl:477` 起）

1. 入参检查：`code` 为空或 `"0"` 直接 RETURN（`cl_err.4gl:553-555`）。
2. 语言别：`g_lang` 为空时取参数 `E-SYS-2007`（`cl_err.4gl:563-567`）。
3. 取讯息：`SELECT gzze003,gzze004,gzze005,gzze006,gzze007,gzze008 FROM gzze_t WHERE gzze001=? AND gzze002=?`，用 `g_errparam.code` + 语言别（`cl_err.4gl:585-589`）。
4. 查不到：`SQLCODE=100` → 显示 `Error:原始訊息 <code> 暫時無法從 azzi920 查出`；`-400`（表不存在）→ `Error: azzi920 表暫時無法查詢...`（`cl_err.4gl:592-601`）。
5. `type` 未设 → 取 `gzze007`（`cl_err.4gl:656-658`）。
6. `replace` 有值 → 对 `gzze003`/`gzze004`/`gzze006` 三栏都做替换（`cl_err.4gl:660-664`）。
7. `sqlerr` 有值 → 追加 `SQLERRMESSAGE:` 到 `gzze006`（`cl_err.4gl:666-668`）。
8. `extend` 有值 → 并入 `gzze006`（进阶讯息）**例外**：`code='!'` 时改放在主讯息（`cl_err.4gl:705-715`）。
9. popup 决策：背景作业强制 `FALSE`；`gzze008='Y'` 强制 `TRUE`；未设视为 `FALSE`（`cl_err.4gl:670-681`）。
10. `popup=TRUE`：开 `cl_err_s01` 视窗，标题/图示由 SCC 106 决定（`cl_err.4gl:842-859`）；`popup=FALSE`：走 `ERROR "(" code ")" 讯息`（`cl_err.4gl:982-987`）。
11. 结束后 `INITIALIZE g_errparam TO NULL`（`cl_err.4gl:996-998`）→ **每次呼叫前都要重新设值**。

### 8.3 `%1` 占位符替换规则（`cl_err_replace_msg`）

- 位置：`g_errparam.replace[i]` 对应讯息文字里的 `%i`：`replace[1]` → `%1`，`replace[2]` → `%2`…
- 实现：从 `%19` 倒着替换到 `%1`，避免把 `%19` 误判成 `%1`；先 `cl_str_replace_init()` 设成全部取代：`cl_err.4gl:1411-1421`
- 大小写/顺序：只处理数字型占位符；`%` 后面直接接序号，超过 `replace.getLength()` 的 `%n` 不会被替换（`cl_err.4gl:1413-1421`）
- 同一段替换也用在「建议处理方式」与「程式人员详细讯息」（`cl_err.4gl:660-664`），以及 `cl_getmsg`/`cl_getmsg_parm`/`cl_getmsg_gen`（`cl_getmsg.4gl:89`、`111-113`、`147-149`）
- 取代字串里有 `%` 不会被二次解释（`cl_str_replace` 逐字串替换，`cl_err.4gl:1420`）

`-263` 是唯一会被额外加工的错误码：会去 `gv$locked_object` 查出锁定者并附在讯息后（`cl_err.4gl:610-629`）。

### 8.4 查询工具 `tt dict msg` 与字段对应

| `tt dict msg` 输出键 | 对应表/栏位 |
|---|---|
| 编号 | `gzze_t.gzze001` |
| 语言 | `gzze_t.gzze002` |
| 文本 | `gzze_t.gzze003` |
| 建议处理 | `gzze_t.gzze004` |
| 建议作业 | `gzze_t.gzze005` |
| 作业名称 | `gzzal_t.gzzal003`（按 `gzze005` + 语言别 join，见 `azzi920.4gl:2965`） |
| 技术细节 | `gzze_t.gzze006`（注意：azzi920 画面 42s 把它叫「程序人员详细消息」） |
| 类型码 | `gzze_t.gzze007` |
| 强制开窗 | `gzze_t.gzze008` |
| 状态 | `gzze_t.gzzestus` |

用法示例：`tt dict msg azz-00041 --at <测试环境>@<ENT>`、`tt dict msg "sub-01302,lib-00623" --at <测试环境>@<ENT>`。

### 8.5 可复制的 4GL 片段

① 最小可用（来自 azzi920 自己的写法：`azzi920.4gl:1965-1968`）

```4gl
CALL azzi920_check_gzze001()          # 或任何回传 g_errno 的检核
IF NOT cl_null(g_errno) THEN
   LET g_errparam.popup = TRUE
   CALL cl_err()                      # g_errparam.code 已由检核函数设好
   NEXT FIELD gzze001
END IF
```

② 带 `%n` 替换（来自 `azzi920.4gl:2070-2075`）

```4gl
INITIALIZE g_errparam TO NULL
LET g_errparam.code = "azz-00372"
LET g_errparam.extend = "azz-00372"
LET g_errparam.replace[1] = ls_str     # 对应讯息里的 %1
LET g_errparam.popup = TRUE
CALL cl_err()
```

③ 带 `exeprog` + `gzze005=':EXEPROG'` 的完整范式（来自 `aloq210.4gl:3336-3351`，本支 azzi920 只消费不产生）

```4gl
INITIALIZE g_errparam TO NULL
LET g_errparam.extend    = ''
LET g_errparam.code      = l_errno                 # 例：sub-01302
LET g_errparam.replace[1] = 'azzi910'              # %1
LET g_errparam.replace[2] = cl_get_progname('azzi910',g_lang,'2')   # %2
LET g_errparam.exeprog    = 'azzi910'              # sub-01302 的建议作业是 :EXEPROG
LET g_errparam.popup      = TRUE
CALL cl_err()
```

④ 旧 API 不要再用：`cl_err_msg()` 已标注 `#  !勿再使用此FUNCTION!`（`cl_err.4gl:1159`）。

---

## 9. 易错点（每条附证据）

1. **纯数字不加 `-` 一定被挡**。全数字且首字不是 `-` → `li_status=-1` → `azz-00041`（标准）/`azz-00284`（客制）。`azzi920.4gl:3835-3840`、`4017-4023`。
2. **`-` 开头的纯数字通过检核，但不会写「归属行业别」**。`gzze009="sd"` 的赋值在 `LI_STATUS = 0` 分支内，而 `cl_chk_num` 把 `-` 当合法字符，`"-264"` 会被判为「全数字」（`li_status=1`），进不去那一段。DB 实测 `-100`/`-1000` 的 `gzze009` 为 NULL，与代码一致。`azzi920.4gl:3829-3843`、`cl_chk.4gl:315`、`cl_chk.4gl:344-345`。
3. **`分类码-NNNNN` 的流水号必须正好 5 码**，唯一例外是 `lib`/`sub`/`qry`/`clib`/`csub`/`cqry`（`lib-423` 合法）。`azzi920.4gl:3986-4004`、`3980-3984`。
4. **2 码前缀不是行业码 → `azz-00304`**；3 码前缀既不是模组也不是 std/tsd → `azz-00305`；后缀不是 5 码 → `azz-00041`/`azz-00284`。`azzi920.4gl:3918-3929`、`3986-4004`。
5. **`sd` 不能当前缀**：`sd-00001` 会被 `azz-00179`（sd属于标准行业）挡下，尽管 `sd` 在 `gzoi_t` 里是登记行业。`azzi920.4gl:3940-3948`。
6. **行业环境（`DGENV="s"` 且 `TOPIND` 非 `sd`）另有一道前置闸**：`-` 前的字串若不是 `gzoi_t` 里的行业码，直接 `azz-00378` 并 RETURN（不写 gzze009）。`azzi920.4gl:3801-3818`。
7. **同一条讯息语句只允许同语系一份**：简繁比对限定「同一语言别」（`AND gzze002 = <当前语系>`），跨语系重复不算重复；但简繁会自动互转并各存一份，所以看起来像两条记录。`azzi920.4gl:2051-2057`（注释 `#160923-00018 #1` 说明「檢查原則要在『同一語系』下，才算數」在 `azzi920.4gl:23`）。
8. **中文语系会自动多出一笔**：新增 zh_TW 会自动补 zh_CN（反之亦然），同一次交易内插入第二笔；目的语系已有该编号则跳过。`azzi920.4gl:1691-1706`、`4338-4343`。
9. **禁用字词会先「新增成功再回滚」**：`azzi920_data_trans()` 触发 `lib-00623` 后，`azzi920.4gl:1709-1714` 才 `s_transaction_end('N','0')` + `CANCEL INSERT`；字词清单在 `cl_trans_code_gzoy` / `gzoz_t`，错误由 `cl_trans.4gl:416-431` 产生。
10. **标准/客制环境的编号开头字母限制**：`DGENV="s"` 不许 `c` 开头（`azz-00071`）；`DGENV="c"` 必须 `c` 开头（`azz-00198`），只放行 `topapp` 帐号的 `tsd-` 与 `e` 开头。`azzi920.4gl:4131-4144`（文件头三条异动也说明这是历史修补重点：`azzi920.4gl:21-24`、`azzi920.4gl:34`）。
11. **改/删既有编号会被环境规则挡住**：标准码在客制环境不可改删（`azz-00285`），客制码在产中不可改删（`azz-00286`）。`azzi920.4gl:4157-4194`、`1981-1992`、`2440-2448`、`1791-1799`、`2794-2802`。
12. **改编号时检核用的是「旧编号」**：`azzi920_check_gzze001_3(g_gzze_d_t.gzze001)` 用的是备份值，不是画面上改后的值。`azzi920.4gl:1983`、`2440`、`2794`。
13. **只改讯息内容不会重跑编号规则**：`azzi920_check_gzze001()` 只在 `l_cmd='a'` 或编号/语言别变更时才跑。`azzi920.4gl:1952`、`1981`、`2084-2085`。
14. **新增预设值容易被忽略**：讯息类型预设「1=错误」、强制开窗预设 `N`、状态预设 `Y`；忘改类型会变成红色错误弹窗。`azzi920.4gl:1622-1624`、`cl_err.4gl:654-658`。
15. **`gzze005` 填了不存在的作业编号会被挡**（`v_gzzz001` + `aoo-00120`），但填 `:EXEPROG` 是免检的合法值。`azzi920.4gl:2150-2176`。
16. **复制上一笔会清掉双主键**：`controlo` 复制后把 `gzze001`/`gzze002` 清成 NULL；没有上一笔则 `adz-01032`。`azzi920.4gl:2577-2590`。
17. **`<人员>_query` 是绑帐号的测试残留**：按钮只在 `DGENV='s'` 且 `ZONE='<DEV_ZONE>'` 显示，且写 log 的逻辑绑死 `g_user='<工号>'/g_account='<账号>'` 与 `g_user='<工号>'/g_account='<账号>'` 两组身份。`azzi920.4gl:498-500`、`1648-1650`、`1748-1749`、`2515-2516`、`2649-2650`。
18. **`<人员>_query` 会暂时改 `g_max_rec`**：改用参数 `E-SYS-0001` 的 `gzsz008`，查完还原。`azzi920.4gl:4282-4289`。

---

## 10. 未解 / 待确认

1. **`azzi920_mask.4gl` 不在本环境镜像**：`azzi920.4gl:3701` `&include "erp/azz/azzi920_mask.4gl"`，镜像内 `erp/azz/azzi920_mask.4gl` 不存在，因此 `azzi920_gzze_t_mask()` / `azzi920_gzze_t_mask_restore()` 的遮蔽栏位清单与行为读不出来。
2. **行业环境分支的真实效果需真机验证**：按代码，`DGENV="s"` 且 `TOPIND<>"sd"` 时，凡 `-` 前字串不是 `gzoi_t` 行业码者一律设 `azz-00378` 并 RETURN（`azzi920.4gl:3801-3818`），这会连带挡住 `lib-`/`std-`/`tree-`/`fetch` 等标准码；代码路径如此，但实务上这类主机是否真会这样挡，需在行业主机跑一次确认。
3. **ERP 客户端菜单路径未取证**：镜像内没有客户端菜单资料，本文只给出设计器侧入口（`SpecDesignerMainWindow.xaml:410-445`）。ERP 客户端「系统管理/共用」下的实际菜单路径需 `tt dict` 菜单相关命令或真机确认。
4. **`gzze009` 的 ComboBox 选项来源未知**：42f 里 `gzze009` 是 `ComboBox hidden="1"`，但 `azzi920.4gl` 只有对 `gzze007`（`306`）与 `gzze002`（`316-317`）设 combo，未见任何设定 `gzze009` 选项的调用。
5. **b* 模组分支（`azzi920.4gl:3989-3994`）在本环境无法实测**：`gzzj_t` 无 `b%` 开头记录，`gzzj003[2,3]` 的取值语义（归属模块编号的第 2-3 码如何对应行业）只能从代码推定，未见资料佐证。
6. **`g_errparam.param` 本版无人消费**：栏位在 `top_global.inc:104` 声明、`azzi920.4gl:79` 重抄，但 `cl_err.4gl` 全文没有引用；其预期用途（JSON 参数传给建议作业）需别处（如 `cl_ap_url` 调用端）确认。
7. **`v_gzzz001` 校验带值内容未展开**：`azzi920.4gl:2162` `cl_chk_exist("v_gzzz001")`，需查 `v_gzzz001` 的 SQL 与 `dzcd_t` 设定才能说明它到底校验 `gzzz_t` 还是 `gzzal_t`。
8. **42s 与 4gl 是否同版无法验证**：42s 只是编译后的字符串表（二进制，27 个键），档内无版本号可比对。
9. **`g_argv[1]="debug"` 的实际用法未知**：`azzi920.4gl:3815`、`2076` 都以 `g_argv[1]='debug'` 当旁路开关，但档内没有任何说明文字或设定处。
