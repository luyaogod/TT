# 版本与下载通道（签出 / 下载 / 上传校验）

> 本组回答一个问题：**为什么一个自己压缩出来的 `.tzc` 会被服务器拒收，而设计器下载的包就不会。**
> 结论：`.tap` 根属性 `ver` 是"签出版次"，由 `adzp110` 在**生成 `.tap` 时**写入；上传时 `sadzp060_2_chk_permission`
> 拿它跟 `dzaf_t` 的当前程式版次比对，不等即拒（`adz-00222`，外层统一包成 `adz-00152`）。
> 而服务器 `erp/<模块>/dzx/tap/<程序>.tap` 是**上一次上传成功时落下的副本**，版次天然落后一格。

本目录语料（快照 2026-12-10，源 `D:\APPS\TT Desktop\mirror\福联测试tst\erp\adz\4gl`）：

| 文件 | 大小 | 角色 |
|---|---|---|
| `adzp050.4gl` | 568,833 B | **数据下载工具**（程序类别 P），签出/下载的主程序与 UI |
| `sadzp050_zip.4gl` | 144,570 B | 打包压缩、`.vfy` 生成、dev 档清单 |
| `sadzp050_apt.4gl` | 13,797 B | `.apt`（客制路径清单）档 |
| `adzp110.4gl` | 55,273 B | **`.tap` 生成器**（`#cch:adzp110主要是單純產生tap檔`）—— 版次在这里被写进 `.tap` |
| `sadzp200_ver.4gl` | 27,556 B | **版次解析器**：`get_curr_ver_info` / `get_curr_pr_version` / `get_max_construct_version` |

> `adzp069.4gl` 头部与 `adzp110.4gl` **逐字相同**（疑似同源副本），同样有 `setAttribute("ver", ...)`（L237），本次未展开分析。

上传侧的三支（`adzp080` / `sadzp060_2` / `sadzp060_8`）已在 `01-server/orchestration/`，本文直接用。

---

## 1. 三个计数器：`dzaf_t`

`dzaf_t`（规格与程序版本历程对应表）主键 = `dzaf001 建构编号` + `dzaf002 建构版号` + `dzaf005 建构类型` + `dzaf010 识别标示(c/s)`。

| 字段 | 含义 | 落到哪个文件 |
|---|---|---|
| `dzaf002` | 建构版号（签出一次 +1） | `dzhi_t.dzhi002` 版次 |
| `dzaf003` | **规格**版号 | `<程序>.tsd` 根属性 `ver` |
| `dzaf004` | **程式**版号 | `<程序>.tap` 根属性 `ver` |
| `dzaf010` | `c` 客制 / `s` 标准 | 查版次时**先 c 后 s** |

取"当前版次"分两层，**不是**简单 `max(dzaf004)`：

1. `sadzp060_2_get_curr_ver_info()`（`sadzp060_2.4gl:2029`）先定**用哪条线**：先按 `dzaf010="c"` 查，查不到再回落 `"s"`（L2041-2051）。
2. 具体版次由 `sadzp200_ver_get_curr_ver_info()`（`sadzp200_ver.4gl:130`）解析：
   - `dzaf002` 为空/0 时，取 `max(dzaf002)`（`sadzp200_ver.4gl:362-387`，条件 = `dzaf001` + `dzaf005` + `dzaf010`）；
   - 然后**取"那一行"的版次**：`get_curr_pr_version`（L417-442）是 `where dzaf002 = ?` 的**等值**取 `dzaf004`；
     规格侧 `get_curr_sd_version`（L389-413）同理取 `dzaf003`。
   - `max(dzaf004)` 是另一支 `get_max_pr_version`（L471+），用于"取前一版次"等场景，别混用。

等价 SQL（CODE 版次）：

```sql
select coalesce(dzaf004,0)
  from dzaf_t
 where dzaf001 = :prog
   and dzaf002 = (select max(coalesce(dzaf002,0))
                    from dzaf_t
                   where dzaf001 = :prog and dzaf005 = :type and dzaf010 = :env)
   and dzaf005 = :type
   and dzaf010 = :env;
```

> 源码里 `dzaf007`（ERP 编号）/ `dzaf008`（ERP 版本）两个过滤是**被注释掉**的（见 `sadzp200_ver.4gl:379-380`、`434-435`），
> 所以实务上同一程序同一环境只有一条线参与比较。

`get_spec_curr_revision` 取 `dzaf003`（`sadzp060_2.4gl:1977`）、`get_code_curr_revision` 取 `dzaf004`（L2009）。

实测（福联测试tst / ent 1108，2026-12-04）：

```
dzaf001   dzaf002 dzaf003 dzaf004 dzaf010
axcq513         1       1       1  c
axcq513         2       2       2  c
axcq513         3       3       3  c
axcq513     20..91  9..18  20..91  s      ← 标准线独立计数，互不干扰
```

**关键**：版次是在**签出**时涨的，不是在改文件时。`sadzp060_4.4gl:681-699` 写得很直白：

```bdl
LET l_new_dzaf002 = po_prev_ind_dzaf.dzaf002 + 1
LET lo_ind_dzaf.dzaf003 = po_prev_ind_dzaf.dzaf003 + 1     # 规格版次 +1
IF g_type="M" OR g_type="S" OR g_type="Q" THEN
   LET lo_ind_dzaf.dzaf004 = po_prev_ind_dzaf.dzaf004 + 1  # 程式版次 +1
```

---

## 2. 签出 / 下载链

```
adzp050（数据下载工具）
 └─ adzp050_download_code_pack()            adzp050.4gl:6194 / 6257
     └─ sadzp050_zip_compress_to_code_zip() sadzp050_zip.4gl:225
         ├─ sadzp050_zip_get_dev_list('ADZP050_DEV_CODE_LIST', ...)   sadzp050_zip.4gl:313
         ├─ （差异下载 tzx 分支另走 .tap.src 逻辑）                    sadzp050_zip.4gl:380-448
         └─ 压缩 → sadzp050_zip_download_code_zip()                   adzp050.4gl:6263
```

### 2.1 版次写在哪：`adzp110.4gl:243`

```bdl
CALL lo_xml_tap_elements.setAttribute("ver",ls_version)
```

`adzp110` 的职责就是"單純產生 tap 檔"：它从 `dzx` 的设计资料（`dzba_t`/`dzbc_t`/`dzax_t`…）重新拼出 `.tap`，
顺带写 `ver` / `booking` / `zone` / `erpver` / `module` / `identity`。

### 2.2 ⚠️ 易错点：`sadzp050_zip.4gl:654` 写的**不是** `.tap`

```bdl
LET ls_vfy_filename = ls_temp_path,ls_separator,ls_file_name,".vfy"   # L641
...
CALL lo_xml_tap_elements.setAttribute("ver",ls_version)               # L654
```

这整支函数（L590-683）产出的是 **`.vfy`**（4RP/XRP 的上传校验清单），它的根元素碰巧也叫 `add_points`，
属性名也一模一样 —— 极容易当成"`.tap` 版次写入点"。真正的 `.tap` 版次只在 `adzp110`。

---

## 3. 上传校验链

```
adzp080（上传 UI）
 ├─ adzp080_upload_package()                       adzp080.4gl:454
 │   └─ sadzp060_run() → sadzp060_2_chk_permission()
 └─ adzp080_adjust_version_update()                adzp080.4gl:638（成功后）
     └─ sadzp060_8_modify_curr_ver()
```

`adz-00152` 只是外层壳：`adzp080.4gl:284-291` 在 `adzp080_upload_package()` 返回失败时统一报这个码，
正文用的是内层 `sadzp060_2` 拼出来的消息。**看到 `adz-00152` 一定要往内层看**。

### 3.1 校验顺序（`sadzp060_2_chk_permission`）

| 序 | 检查 | 位置 | 失败码 |
|---|---|---|---|
| 1 | 按类别选文件：`CODE→<prog>.tap`、`SPEC→<prog>.tsd`、`4RP/XRP→<prog>.vfy` | `sadzp060_2.4gl:167-193` | `adz-01856` |
| 2 | `zone` 与服务器 `ZONE` 一致 | L205-212 | `adz-00122` |
| 3 | 文件 `erpver` 与服务器 `ERPVER` 兼容 | L216-226 | `adz-01302` |
| 4 | **文件 `ver` == `dzaf_t` 当前版次** | L230-262 | **`adz-00222`** |
| 5 | ALM 签出人必须是当前账号 | L263-294（`have_checked_out` L440-505） | `adz-00315` / `adz-00351` |
| 6 | `dzlm009`(CODE)/`dzlm006`(SPEC) 与版次一致 | L278-291 | `adz-00785` |
| 7 | `free_style` 与服务器 `dzax_t` 一致 | L296-324 | `adz-00904` |
| 8 | 文件 `designer_ver` 与服务器设计器版本一致 | L332-334 | — |
| 9 | 行业环境还要 `booking="Y"` | L264-270 | `adz-00827` |

第 4 步就是报错正文的出处：`adz-00222` 的替换串是 `程序|类别|文件版次|dzaf_t 版次`，
渲染出来就是"程序编号axcq513对应之CODE要更新的版次2与dzaf_t的最大版次 3 不相同"。

**注意顺序**：版次（4）在签出人（5）之前。所以"只把 `ver` 改对"能过第一道，但仍要求**同一个账号还挂着 CODE 签出**。

### 3.2 上传成功后：只改 `status`，不改 `ver`

`adzp080_adjust_version_update()`（`adzp080.4gl:638-654`）→ `sadzp060_8_modify_curr_ver()`
（`sadzp060_8.4gl:13-60`）：打开服务器 `dzx/tap/<程序>.tap`，逐节点 `setAttribute("status","u")`
（`sadzp060_8_set_status`，L194-206），再用 `format-pretty-print` 存回（L228-250）。

**这支函数全程不写 `ver`。** 所以服务器 `.tap` 的版次是被"上传时整份覆盖文件"带过去的 ——
这也解释了为什么它的 mtime/格式看起来像"被重存过"，但版次仍是上传时那个值。

---

## 4. 关键：两个"视图"不是同一个东西

| | 服务器 `erp/<模块>/dzx/tap/<程序>.tap` | 签出包内的 `<程序>.tap` |
|---|---|---|
| 来源 | 上一次**上传成功**时落盘 | `adzp110` 按当前设计资料**重新生成** |
| `ver` | 上次上传时的程式版次 | **本次签出版次**（+1） |
| 形态 | `sadzp060_8` 用 `format-pretty-print` 重存，`status` 被刷成 `u` | 生成器原始输出，带 `<?xml ...?>` 声明 |
| 用途 | 运行时/服务端基线 | 交给设计器编辑，之后原样回传 |

### 4.1 实证（axcq513，2026-12-04）

同一程序、同一时刻的两份 `.tap`：

| | `.tap` 字节 | 首行 | `ver` | `booking` |
|---|---|---|---|---|
| 设计器下载包（22:19 签出） | 1,110,437 B | `<?xml version="1.0" ...?>` | **3** | `Y` |
| 服务器 `dzx/tap`（上传前） | 1,128,151 B | `<add_points ...>` 直接开头 | **2** | `Y` |

差 17.7 KB、格式不同、版次差 1 —— 这就是"自己压缩的包为什么传不上去"的全部原因。

### 4.2 时间线实证（两个程序）

| 程序 | 签出 | 上传 | 上传前服务器 `.tap` ver | 结果 |
|---|---|---|---|---|
| `axmt540_wf` | 21:44:42 D/CODE rev3 | 21:52:05 U/CODE rev3 | 3（上一次上传留下的） | ✅ 通过 |
| `axcq513` | 07-27 rev2 → 12-04 22:19:41 D/CODE rev3 | 22:33 用 ver=2 的包 | 2 | ❌ `adz-00152`/`adz-00222` |
| `axcq513` | 同上 | 22:40:30 U/CODE rev3（包内 `.tap` 已对齐 ver=3） | 3 | ✅ 通过 |

---

## 5. 排查手册

### 5.1 查版次（只读 SQL）

```sql
-- 当前版次：按识别标示(c/s)各取 dzaf002 最大的那一行 —— "当前版次"= 该行的 003/004
select af.dzaf010 识别, af.dzaf002 建构版次, af.dzaf003 规格版次, af.dzaf004 程式版次
  from dzaf_t af
 where af.dzaf001 = 'axcq513' and af.dzaf005 = 'M'
   and af.dzaf002 = (select max(b.dzaf002) from dzaf_t b
                      where b.dzaf001 = af.dzaf001 and b.dzaf005 = af.dzaf005
                        and b.dzaf010 = af.dzaf010)
 order by af.dzaf010 desc;   -- c 优先于 s

-- 签出/上传流水（D=下载 U=上传，dzhi007 型态 SPEC/CODE）
select dzhi002, dzhi003, dzhi007, dzhi009,
       to_char(dzhicrtdt,'YYYY-MM-DD HH24:MI:SS')
  from dzhi_t where dzhi001 = 'axcq513' order by dzhicrtdt;
```

### 5.2 读包里的 `ver`

`.tap` / `.vfy` / `.tsd` 的根元素属性即可；`.tzc` 是 zip，取对应成员读第 1~2 行：

```powershell
Add-Type -AssemblyName System.IO.Compression.FileSystem
$z = [System.IO.Compression.ZipFile]::OpenRead($pkg)
($z.Entries | ? FullName -eq 'axcq513.tap') | % {
  $sr = New-Object System.IO.StreamReader($_.Open(), [Text.Encoding]::UTF8); $sr.ReadToEnd() -split "`r?`n" | select -first 2
}
```

**替换时只能锚根元素**：`ver="N"` 在全档出现多次（`<point>` 上也有），必须用 `^<add_points ... ver="(\d+)"`，
裸替换会改坏加点版本。

### 5.3 错误码对照

| 错误码 | 含义 | 修复方向 |
|---|---|---|
| `adz-00152` | 外层壳：上传包处理失败 | **往内层消息看** |
| `adz-00222` | 包内 `ver` ≠ `dzaf_t` 当前版次 | 对齐版次，或重新在设计器下载一份包 |
| `adz-00122` | `zone` 不符 | 包与目标环境不是同一 zone |
| `adz-01302` | `erpver` 不兼容 | 设计器/服务器 ERP 版本不一致 |
| `adz-00315` / `adz-00351` | 未签出 / 被他人签出 | 用签出人本人的账号上传 |
| `adz-00785` | ALM(dzlm) 版次与 `dzaf_t` 不一致 | 重新签出 |
| `adz-00904` | 服务器已转 FreeStyle，客户端还是标准 | 重新下载 |
| `adz-00827` | 行业环境未签出（`booking≠Y`） | 先签出 |

---

## 6. 对工具化的含义（写给 tt 这类工具）

1. **读服务器 `.tap` ≠ 拿到签出包**。两者版次、格式、`status` 都不同。任何"在本地复刻签出包"的做法都只是**近似**。
2. **版次不能猜**：签出会让 `dzaf_t` +1 而服务器 `.tap` 不动，这段窗口里用服务器材料打出来的包**必然**被 `adz-00222` 拒。
3. **不要替用户签出**：`adzp050` 会真实涨版次并占用 ALM 签出，只读场景（浏览、检索、定位）不该触发。
4. **能做的近似**：读 `dzaf_t` 当前版次 → 把本地材料 `.tap` 的 `ver` 对齐 → 打包。可用，但要向用户明示"这是用服务器副本改写版次，不是签出包"，且仍受第 5 道门（签出人）约束。
5. **`gen pack` 之类"只压缩不重产"的说法要加限定**：压缩确实可以本地做，但**版次戳是生成侧的事**，缺了它包就不合法。
6. **已落地的第一半（2026-12-10）**：`tt dev status --rev` —— 不改变"`status` 默认离线"的前提下，
   按本文 §1 的**两层语义**（先 `max(dzaf002)`、再取该行的 `dzaf004`）查 `dzaf_t`，与工作区材料里
   `.tap` 的 `ver` 对照，输出"一致 / 少 1 版 / 不一致"。查库失败只降级成一行 Note，不影响其它状态字段。
   配套的 `devdata.SetTapVer` 提供"只改根元素那一处 `ver`"的安全写入（全档 `ver="N"` 有 4 处，裸替换会改坏加点版本）。
   目前 **只做可见化、不自动改版次** —— 对齐仍要人显式决定（理由见第 3、4 点）。

---

## 7. 与主文档的关系

- 生成链（`.tsd`→`.tab`→`.tgl`→`.4gl`）见 [ARCHITECTURE.md](../../ARCHITECTURE.md) §2~§6
- 加点与重产语义见 ARCHITECTURE §8
- 本文补的是 ARCHITECTURE §9「版本、兼容与已知脆弱点」原本缺失的一整条通道
