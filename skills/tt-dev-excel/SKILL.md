---
name: tt-dev-excel
description: 在 T100 里开发 Excel 导入/导出客制时使用：用 azzp661xlsx（azzp661py）这个 Python 包生成带格式/示例的 xlsx 模板，并对用户回填的数据做导入前检核（类型/长度/必填/SCC，错误单元格刷红+批注）。本技能给出 JSON 契约、Python 包 API、cl_progress 进度条公共函数、检核失败回传用户原目录的做法、4GL 调用样板与排错清单。触发词：开账导入、Excel 模板、导入检核、azzp661、导出 Excel、客制导入、xlsx 模板。
---

# tt-dev-excel：T100 Excel 导入/导出客制

> 现成范本：**开账数据导入作业 azzp661**（`com/sub/4gl/s_azzp661.4gl`）。它把"产模板/检核数据"交给了
> 服务器上的 Python 工具 `azzp661xlsx`，4GL 只负责拼 JSON、调命令、上下传文件。本技能就是把这套做法
> 抽出来，任何作业都能照抄。

---

## 0. 先分清能力边界

| 你要的 | 谁来做 |
| --- | --- |
| 生成"带表头说明/类型/必填黄底/示例数据/单元格格式"的 xlsx 模板 | ✅ Python 包 `gen_template` |
| 用户填完后、**入库前**检查类型/长度/必填/SCC，错误单元格刷红+写批注 | ✅ Python 包 `check_data` |
| 把 Excel 数据写进数据库 | ❌ 包不管，自己写 4GL（POI 读 xlsx → INSERT/MERGE） |
| 业务规则校验（开窗存在性、勾稽、由下单身回写、校验元件…） | ❌ 包不管，自己写 4GL |

一句话：**这个包 = "Excel 的皮"（模板格式 + 单元格级类型校验），"肉"（业务与入库）还是 4GL。**

---

## 1. 依赖与环境（开工前先确认）

### 1.1 服务器侧

```bash
# 入口脚本（内容一般就是一行 python3）
ls -l  $UTL/bin/azzp661py.sh
cat    $UTL/bin/azzp661py.sh
#   → /usr/local/python3.6.4/bin/python3 $UTL/bin/azzp661xlsx/azzp661py "$@"

# 包本体（目录，不是文件）
ls     $UTL/bin/azzp661xlsx/azzp661py/__main__.py
cat    $UTL/bin/azzp661xlsx/azzp661py/version.py     # 1.0.3

# 可写目录（多用户共用，通常 777）
ls -ld $UTL/bin/azzp661py.data        # 校验规则缓存
ls -ld $UTL/bin/azzp661xlsx           # 模板缓存（若你自己做缓存）
ls -ld $TEMPDIR                       # 运行时交换目录

# 冒烟
$UTL/bin/azzp661py.sh -V              # 1.0.3
$UTL/bin/azzp661py.sh -h              # 能打出中文帮助 = locale 正常
```

| 项 | 值 |
| --- | --- |
| 解释器 | `/usr/local/python3.6.4/bin/python3`（写在 `azzp661py.sh` 里；最低 3.6） |
| 第三方依赖 | **不走 pip**：`openpyxl 3.0.3` + `jdcal` + `et_xmlfile` 已内置在 `$UTL/bin/azzp661xlsx/lib` |
| 支持语系 | `zh_TW / zh_CN / en_US / es_ES / pt_PT / th_TH / vi_VN`（由 `locale.getlocale()` 决定） |

> ⚠️ 不要把系统里的 openpyxl 装到 3.1+：`openpyxl>=3.1` 删了 `YELLOW` 常量，`gen.py` 会直接
> `ImportError: cannot import name 'YELLOW'`。始终用包里自带的 `lib/`。

### 1.2 4GL 侧

```4gl
IMPORT os                       # 路径/文件
IMPORT util                     # util.JSONObject.parse
IMPORT JAVA java.io.InputStream
IMPORT JAVA java.io.FileInputStream
IMPORT JAVA org.apache.poi.xssf.usermodel.XSSFWorkbook   # 读回 xlsx 时
IMPORT JAVA org.apache.poi.xssf.usermodel.XSSFSheet
IMPORT JAVA org.apache.poi.xssf.usermodel.XSSFRow
IMPORT JAVA org.apache.poi.xssf.usermodel.XSSFCell
```

用到的 T100 公共函数（都在 `$COM/lib/4gl`，程序里直接 CALL，无需显式 IMPORT）：

| 函数 | 用途 |
| --- | --- |
| `cl_client_browse_file()` | 客户端选文件，`RETURNING` 完整路径 |
| `cl_client_upload_file(客户端路径, 服务器路径)` | 上传到服务器（返回 TRUE/FALSE） |
| `FGL_PUTFILE(服务器路径, 客户端路径)` | 服务器文件下发到客户端 |
| `cl_progress_bar / cl_progress_ing / cl_progress_bar_close` | 进度条（见 §6） |
| `cl_replace_str` / `cl_str_replace_multistr` | 字符串替换（回传路径用） |
| `cl_err()` + `g_errparam` | 弹系统消息 |

### 1.3 本机自测（可选）

不想连服务器也能验证模板/检核逻辑：把 `$UTL/bin/azzp661xlsx` 整个目录复制到本机，用 Python 直接跑。
Windows 上要补两个垫片（服务器上没有这些问题）：

1. `locale.getlocale()` 不是 7 种语系之一 → `UnboundLocalError`；调用前 `locale.getlocale = lambda *a,**k: ('zh_CN','UTF-8')`；
2. 本机装的新版 numpy 会让 openpyxl 3.0.3 崩（`numpy.float` 已删）；`sys.modules['numpy'] = None` 模拟服务器；
3. `PYTHONUTF8=1`，否则 `gen_template` 用 GBK 读 JSON 会失败。

---

## 2. 两个命令与返回协议（最容易踩的坑）

```bash
# 产模板：JSON 由 4GL 生成
cd $TEMPDIR && azzp661py.sh -a gen_template -f ./xxx.json  2> xxx.log

# 检核：xlsx 由用户上传
cd $TEMPDIR && azzp661py.sh -a check_data   -f ./xxx.xlsx  2> xxx.log
```

**结果 JSON 打在 stderr，退出码恒为 1（成功也是 1）。** 工具用 `raise SystemExit(json字符串)` 结束，
Python 把字符串打到 stderr 并以 1 退出。因此：

- 必须 `2> log` 才能拿到结果；不能靠 `$?` 判成败；
- 4GL 里逐行读 log，**只解析行首是 `{` 的那行**（防 `SyntaxWarning` 等噪声）；
- 一次调用只输出一行 JSON。

| 场景 | success | checkingPass | templateFile | error |
| --- | --- | --- | --- | --- |
| gen_template 成功 | `true` | — | 生成的 xlsx 路径 | `""` |
| gen_template 失败 | `false` | — | `""` | 解析/生成错误 |
| check_data 通过 | `true` | `true` | 传入的 xlsx | `""` |
| check_data 数据不合格 | `true` | `false` | 传入的 xlsx | 固定提示「…已用红色填充单元格…」 |
| check_data 结构不合格（未知页签/字段） | `true` | `false` | 传入的 xlsx | 具体错误 |
| check_data 跑不起来（文件/元数据/缓存） | `false` | `false` | `""` | 具体错误 |

> 注意：**"数据不合格"是 success=true + checkingPass=false**，不是失败；只有工具本身跑不起来才 success=false。

### 2.1 三个缓存，别搞混

| 缓存 | 位置 | 失效 |
| --- | --- | --- |
| uuid 映射 | `$UTL/bin/azzp661py.data/uuid.data` | 删了下次 gen_template 重建 |
| 校验规则 | `$UTL/bin/azzp661py.data/<uuid>` | 模板 uuid 变了就找不到；Python 大版本升级可能读不出 |
| 模板成品（可选） | `$UTL/bin/azzp661xlsx/*.xlsx` | 你自己决定要不要缓存（azzp661 用 `gzal013` 控制） |

`check_data` 靠 xlsx 隐藏页 A1 的 **uuid** 找规则缓存；缓存丢了可以加 `--json <模板属性.json>` 现场构造规则
（但 azzp661 的 4GL 没传，所以清缓存后旧模板会检核失败，得重新导出模板）。

---

## 3. 模板属性 JSON 契约

### 3.1 结构

```json
{
  "lang": "zh_CN",                       // 7 种语系之一
  "prog": "axmt500_wf",                  // 作业编号（只用于 uuid 命名）
  "format": "epi",                       // 格式代号（同一个作业可有多套模板）
  "filename": "/tmp/axmt500_wf_epi.xlsx",// 生成的 xlsx 完整路径
  "sheets": [{
    "sheetName": "EPI信息",
    "cnColumns": [],                     // 需要按 UTF-8 字节限长的字段号
    "exampleData": [],                   // 示例行；空数组 = 模板无示例
    "columns": [
      {"columnId":"xmdducseq","columnName":"项次","columnComment":" ",
       "dataType":"NUMBER","typeAttr":"NUMBER(10)",
       "nullable":false,"isKey":true,"scc":[]},
      {"columnId":"xmdduc001","columnName":"料号","columnComment":" ",
       "dataType":"VARCHAR2","typeAttr":"40",
       "nullable":false,"isKey":false,"scc":[]}
    ]
  }]
}
```

| 层级 | 键 | 必填 | 说明 |
| --- | --- | --- | --- |
| 顶层 | `lang` | ✔ | 7 种之一，决定表头文字与检查提示语 |
| | `prog` / `format` | ✔ | 非空；两者 + uuid 组成规则缓存名 |
| | `filename` | ✔ | 生成的 xlsx 完整路径，目录必须存在可写 |
| | `sheets` | ✔ | 非空数组 |
| sheet | `sheetName` | ✔ | 页签名（如 `sheet1`、`EPI信息`） |
| | `columns` | ✔ | 列定义数组，顺序即从左到右 |
| | `cnColumns` | ✔ | 含中文的 columnId 列表；列表内按 **UTF-8 字节数**限长，否则按字符数 |
| | `exampleData` | ✔ | 示例行数组，可为 `[]`；每个 object 的 key 必须是本 sheet 的 columnId |
| column | 8 个键 | ✔ | `columnId / columnName / columnComment / dataType / typeAttr / nullable / isKey / scc` |
| scc | `value` / `comment` | ✔ | 枚举值 + 说明；`value` 会按列类型校验并转换 |

> 上面的 `//` 注释只为说明，真实 JSON 不能带注释；`nullable/isKey` 是 JSON 布尔（不是 `"Y"/"N"`）。

### 3.2 `dataType` + `typeAttr`

| dataType | typeAttr | 检查 | 单元格格式 |
| --- | --- | --- | --- |
| `VARCHAR2` / `CHAR` | 正整数（长度） | `cnColumns` 内按 UTF-8 字节，否则按字符数 | `@` |
| `NVARCHAR2` / `NCHAR` | 正整数 | 字符数 | `@` |
| `NUMBER` | `NUMBER` / `NUMBER(p)` / `NUMBER(p,s)` | 整数/小数位/范围；**小数位超限报错，不四舍五入** | 千分位数字 |
| `DATE` | `YYYY/MM/DD` | 正则形状 + 日期 | `yyyy/mm/dd;@` |
| `TIMESTAMP` | `YYYY/MM/DD HH24:MI:SS` | 正则 + 时分秒范围 | `yyyy/mm/dd hh:mm:ss;@` |
| `""`（空） | `""` | 只检查非空（NullType） | `General` |

> `nullable=false` = 必填（表头黄底 + `*`），`isKey=true` = 主键（表头显示 `KEY`）。
> `NUMBER(p,0)` 按 `NUMBER(p)` 处理；`NUMBER` 合法写法全大写、括号内不能有空格。

### 3.3 Excel 版面

`standard`（`format != 'simple'`，默认）：

```
R1 字段编号       ← check_data 按这一行认列（columnId）
R2 字段说明
R3 字段类型
R4 格式/精度/长度
R5 (黄底栏位)必填  ← 必填 * / 主键 KEY
R6 SCC
R7.. 示例行（exampleData 有几条写几行）
R(6+n+1) 由此行开始输入→   ← 数据从这一行开始（含）
```

`simple`：表头只有 4 行（栏位说明/长度说明/字段编号/字段名），数据从 `4+n+1` 行开始，check_data 按**第 3 行**认列。

另有一个**隐藏页**「元数据请勿编辑」：A1=模板 uuid，A2=format。删了它 → `没有找到该xlsx的模板元数据`。

> 想让用户"看到格式约束"，靠的就是这 6 行表头 + 黄底 + SCC 说明；不需要在 Excel 里做数据验证。

---

## 4. Python 包 API（二次开发/排错时看）

目录：`$UTL/bin/azzp661xlsx/azzp661py/`

```text
__main__.py          python <目录> 的入口（把上级目录塞 sys.path，再调 main）
__init__.py          main() / check_python_version()
config.py            UUID 页签名、UUID_CELL=A1、FORMAT_CELL=A2、CACHE_DIR、表头行数
response.py          response(success,error_msg,**kwargs) -> json 字符串
modfile.py           change_file_mod(path,lang)：chmod 777
uuidcache.py         UuidCache(cache_dir,lang)：uuid.data 的读写
validate.py          Validator / _ValidationRule / _SheetRule / _ColumnRule
checker/__init__.py  validate_xlsx(xlsx, json_file=None)：check_data 入口
checker/check.py     load_uuid_from_xlsx / check / validate_value / 刷红写批注
xlsxtemplate/__init__.py  gen_template(attr_json)：gen_template 入口
xlsxtemplate/templateobj.py  decode_json / XlsxTemplate / Sheet / Column / Scc
xlsxtemplate/gen.py  gen_xlsx_file / 表头常量 / 写单元格
xlsxtemplate/cell_number_format.py  get_cell_number_format(type)
mtypes/__init__.py   get_type(lang,dataType,typeAttr,nullable,ascii_only)
mtypes/xtype.py      MaxCharStr/MaxBytesStr/Number/Integer/Float/Date/Timestamp/NullType
mtypes/oratype.py    Oracle 类型常量与 NUMBER 正则
mtypes/err_msg.py    7 语系错误文案
```

### 4.1 命令行

```text
-a gen_template|check_data   （必填）
-f 文件（含路径）
--json 模板属性 JSON          （check_data 规则缓存缺失时的兜底）
-V / -h
```

### 4.2 关键 Python 接口

```python
from azzp661py.xlsxtemplate import gen_template      # 失败 raise SystemExit(json)
from azzp661py.checker import validate_xlsx          # 同上

gen_template("/tmp/x.json")
validate_xlsx("/tmp/x.xlsx")                         # 或 validate_xlsx(xlsx, "/tmp/x.json")

from azzp661py.xlsxtemplate.templateobj import decode_json
from azzp661py.validate import Validator
tpl = decode_json(open("/tmp/x.json", encoding="utf-8").read())
v   = Validator.construct("my-uuid", tpl)            # 或 Validator.construct_from_json(json_str)
ok, val = v.validate("123")                          # val = 转换后的值或错误文案
```

| 接口 | 说明 |
| --- | --- |
| `gen_template(attr_json_file)` | 读 JSON → 写 xlsx → 把规则 pickle 到 `CACHE_DIR/<uuid>` → 输出 `{"success":true,"templateFile":...}` |
| `gen_xlsx_file(xlsx)` | 只写 xlsx，返回 uuid（不缓存规则） |
| `validate_xlsx(xlsx_filename, json_file=None)` | 读隐藏页 uuid → 加载规则 → 逐列检查 → 就地刷红/批注 → 输出 `checkingPass` |
| `Validator.load_from_cache(uuid, CACHE_DIR, lang)` | 命中规则缓存 |
| `Validator.store_as_cache(root_dir)` | 规则序列化为 `<root_dir>/<uuid>` |
| `get_type(lang, dataType, typeAttr, nullable, ascii_only)` | dataType+typeAttr → xtype 对象（带进程内缓存） |
| `response(success, error_msg, **kwargs)` | 统一 JSON 出口（`ensure_ascii=False`） |
| `UuidCache(cache_dir, lang)` | `uuid.data` 映射维护；`new_uuid(prog,format)` 每次生成新 uuid |

### 4.3 已知坑（踩过）

- **契约校验的报错分支有 bug**：`XlsxTemplate.construct` 在"缺字段"时引用未赋值的 `lang` →
  `UnboundLocalError`（不会告诉你缺哪个字段）；`Scc.construct` 错误分支引用了不存在的 `lang`。
  → 拼 JSON 时先自己校验（§3 的键一个都别少）。
- `check_data` 会往 **stdout** 打一行 `%d <行号>`（遗留调试 print），不影响 stderr 的 JSON。
- 代码里有 `v is ''` 之类的写法：Python 3.8+ 首次运行会在 stderr 打 `SyntaxWarning`。服务器是 3.6 不会；
  **升 Python 前**要么修代码，要么 4GL 侧只解析行首 `{`（下面样板已经这么做）。
- 语系不在 7 种内时 `main()` 直接 `UnboundLocalError`（`parser` 未赋值）。

---

## 5. 把它用到自己的作业：两条路线

| 路线 | 做法 | 适用 |
| --- | --- | --- |
| ① 蹭 azzp660 配置 | 在 azzp660 登记作业+格式（`gzal/gzan/gzam`），直接调 `s_azzp661_export_json()` / `s_azzp661_excel_chk_col()` | 本来就走开账导入 |
| ② 自造 JSON | 自己拼模板属性 JSON（或从 r.t 生成），只调 Python 命令 | 任意作业/任意表 |

路线 ② 的 JSON 可以从数据字典生成（字段号/中文名/类型/长度/必填/SCC）：

```sql
SELECT d.dzeb002                                   AS column_id,
       NVL(l.dzebl003, d.dzeb003)                  AS column_name,
       g.gztd003                                   AS data_type,
       g.gztd008                                   AS type_len,
       d.dzeb004                                   AS is_key,
       NVL(p.dzep005,'N')                          AS required,
       NVL(d.dzeb006,' ')                          AS attr_code,
       p.dzep011                                   AS scc_code
  FROM dzeb_t d
  LEFT JOIN dzebl_t l ON l.dzebl001 = d.dzeb001 AND l.dzebl002 = 'zh_CN'
  LEFT JOIN gztd_t  g ON g.gztd001 = d.dzeb006
  LEFT JOIN dzep_t  p ON p.dzep001 = d.dzeb001 AND p.dzep002 = d.dzeb002
 WHERE d.dzeb001 = 'apca_t'
 ORDER BY NVL(d.dzeb021, 9999), d.dzeb002;
```

> 类型/长度必须走 `dzeb006 → gztd_t.gztd003/gztd008`，**不能用 `dzeb007/dzeb008`**（那两列是暂存）。
> `gztd008` 的 `"20,6"` → `NUMBER(20,6)`；`attr_code` 属于 `C807,C823,C102,C105,C302,C810,C106,C104,C817,C101,C103,C154`
> 的字段进 `cnColumns`（按字节限长）。

---

## 6. 进度条公共函数（`$COM/lib/4gl/cl_progress.4gl`）

| 公共函数 | 说明 |
| --- | --- |
| `cl_progress_bar(total)` | **弹出进度窗口**（内部 `OPEN WINDOW w_progbar`；`g_bgjob="Y"` 后台作业自动跳过） |
| `cl_progress_ing(msg)` | 计数 +1、刷新 `msg` 与百分比；**到 100% 自动关窗** |
| `cl_progress_counter_increase()` | 只 +1，不刷新 |
| `cl_progress_bar_close()` | 手动关窗（异常提前退出时用） |
| `cl_progress_bar_no_window(total)` / `cl_progress_no_window_ing(msg)` | 不自开窗；调用方自己的画面里要有 `stagenow/stagecomplete` 字段（azzp661 用这种） |

标准用法：

```4gl
LET l_total = l_last - l_start + 1
IF l_total < 1 THEN
   LET l_total = 1
END IF
LET l_done = 0
CALL cl_progress_bar(l_total)

FOR l_r = l_start TO l_last
   LET l_done = l_done + 1
   CALL cl_progress_ing("正在导入数据")     # 到第 total 次会自动关窗

   ...处理这一行...
   IF SQLCA.sqlcode THEN
      CALL cl_progress_bar_close()          # 异常提前退出：手动关
      CALL s_transaction_end('N','0')
      RETURN
   END IF
END FOR

IF l_done < l_total THEN                    # 循环没跑满（比如没有数据）
   CALL cl_progress_bar_close()
END IF
```

要点：`total` 必须 ≥1（否则 `cl_progress_ing` 里除零）；每条路径都要保证窗口被关。

---

## 7. 检核不通过：把刷红文件放回用户上传的原目录

azzp661 的做法（`s_azzp661_excel_chk_col`）：**不覆盖原文件**，在原目录下另存为本次导入的时间戳名。

```4gl
IF NOT l_pass THEN
   # 把完整路径里的"原文件名"换成服务器侧的时间戳名
   LET l_path = cl_str_replace_multistr(l_path, os.Path.baseName(l_path), l_xlsname)
   CALL FGL_PUTFILE(l_target, l_path)        # l_target = $TEMPDIR/<时间戳>.xlsx（已被工具刷红）
   IF cl_null(l_err) THEN
      LET l_err = "Excel数据未通过检核，已回传标注后的文件"
   END IF
   LET l_err = l_err, "\n", l_path           # 提示里带完整路径
   CALL cl_ask_confirm3("", l_err)
   RETURN
END IF
```

- `os.Path.baseName(l_path)` = 原文件名（含扩展名）；
- `cl_str_replace_multistr(路径, 旧串, 新串)`（`com/lib/4gl/cl_str.4gl`）；
- **不要写 `os.Path.join(文件完整路径, 文件名)`** —— 会拼出 `D:\目录\原文件.xlsx\新文件.xlsx` 这种非法路径。
- 想"直接覆盖用户原文件"就把第二行换成 `CALL FGL_PUTFILE(l_target, l_path)`（不替换文件名）。

---

## 8. 4GL 样板

### 8.1 导出模板（拼 JSON → RUN → 读结果 → 下传）

```4gl
PRIVATE FUNCTION myjob_exportexcel_xxx()
   DEFINE l_path, l_ts, l_base, l_jsonname, l_jsonfile, l_xlsfile STRING
   DEFINE l_logname, l_logfile, l_cmd, l_sh, l_line, l_err, l_str STRING
   DEFINE l_ch      base.Channel
   DEFINE l_obj     util.JSONObject
   DEFINE l_success LIKE type_t.num5
   DEFINE l_i       LIKE type_t.num10
   DEFINE l_cols    DYNAMIC ARRAY OF RECORD
          id       STRING,
          name     STRING,
          dtype    STRING,
          attr     STRING,
          nullable STRING,
          iskey    STRING
                   END RECORD

   # 1) 让用户选目录（azzp661 的写法）
   CALL ui.Interface.frontCall("standard","opendir",["C:", "File Browser"],[l_path])
   IF cl_null(l_path) THEN
      INITIALIZE g_errparam TO NULL
      LET g_errparam.code = 'azz-00358'      # 未选择下载路径
      LET g_errparam.popup = TRUE
      CALL cl_err()
      RETURN
   END IF

   # 2) 文件名带 工号+时间戳，避免并发串档
   LET l_ts = YEAR(CURRENT) USING "####", MONTH(CURRENT) USING "&&", DAY(CURRENT) USING "&&", TIME(CURRENT)
   LET l_ts = cl_replace_str(l_ts, ":", "")
   LET l_base = "myjob_xxx_", g_user CLIPPED, "_", l_ts CLIPPED
   LET l_jsonname = l_base, ".json"
   LET l_jsonfile = FGL_GETENV("TEMPDIR") CLIPPED, "/", l_jsonname
   LET l_xlsfile  = FGL_GETENV("TEMPDIR") CLIPPED, "/", l_base, ".xlsx"
   LET l_logname  = l_base, ".log"
   LET l_logfile  = FGL_GETENV("TEMPDIR") CLIPPED, "/", l_logname

   # 3) 列定义
   LET l_cols[1].id = "imaa001"
   LET l_cols[1].name = "料件编号"
   LET l_cols[1].dtype = "VARCHAR2"
   LET l_cols[1].attr = "40"
   LET l_cols[1].nullable = "false"
   LET l_cols[1].iskey = "true"
   # …… 其余列照抄

   # 4) 写 JSON（手工拼；\" 和 \n 在 BDL 字符串里是转义）
   IF os.Path.exists(l_jsonfile) THEN
      IF os.Path.delete(l_jsonfile) THEN END IF
   END IF
   LET l_ch = base.Channel.create()
   CALL l_ch.openFile(l_jsonfile, "a")
   CALL l_ch.setDelimiter("")
   LET l_line = "{\n",
                "  \"lang\": \"", g_dlang CLIPPED, "\",\n",
                "  \"prog\": \"myjob\",\n",
                "  \"format\": \"xxx\",\n",
                "  \"filename\": \"", l_xlsfile, "\",\n",
                "  \"sheets\": [{\n",
                "    \"sheetName\": \"sheet1\",\n",
                "    \"cnColumns\": [],\n",
                "    \"exampleData\": [],\n",
                "    \"columns\": [\n"
   CALL l_ch.write(l_line)
   FOR l_i = 1 TO l_cols.getLength()
      LET l_line = "      {\"columnId\": \"", l_cols[l_i].id, "\", \"columnName\": \"", l_cols[l_i].name, "\", ",
                   "\"columnComment\": \" \", \"dataType\": \"", l_cols[l_i].dtype, "\", ",
                   "\"typeAttr\": \"", l_cols[l_i].attr, "\", \"nullable\": ", l_cols[l_i].nullable, ", ",
                   "\"isKey\": ", l_cols[l_i].iskey, ", \"scc\": []}"
      IF l_i < l_cols.getLength() THEN
         LET l_line = l_line, ","
      END IF
      CALL l_ch.write(l_line)
      CALL l_ch.write("\n")
   END FOR
   CALL l_ch.write("    ]\n  }]\n}\n")
   CALL l_ch.close()

   # 5) 调 Python（结果在 stderr；成功也返回 1）
   IF NOT cl_null(FGL_GETENV("UTL")) THEN
      LET l_sh = FGL_GETENV("UTL") CLIPPED, "/bin/azzp661py.sh"
   ELSE
      LET l_sh = "azzp661py.sh"
   END IF
   LET l_cmd = "cd ", FGL_GETENV("TEMPDIR") CLIPPED, ";", l_sh,
               " -a gen_template -f ./", l_jsonname, " 2>", l_logname
   RUN l_cmd

   # 6) 只解析行首是 { 的行
   IF os.Path.exists(l_logfile) THEN
      LET l_ch = base.Channel.create()
      CALL l_ch.openFile(l_logfile, "r")
      WHILE l_ch.read(l_line)
         IF l_line.getIndexOf("{", 1) = 1 THEN
            TRY
               LET l_obj = util.JSONObject.parse(l_line)
               LET l_success = l_obj.get("success")
               IF NOT l_success THEN
                  LET l_err = l_obj.get("error")
               END IF
            CATCH
            END TRY
         END IF
      END WHILE
      CALL l_ch.close()
   END IF

   # 7) 成功就下发
   IF l_success AND os.Path.exists(l_xlsfile) THEN
      LET l_str = "XXX导入模板.xlsx"
      CALL FGL_PUTFILE(l_xlsfile, os.Path.join(l_path, l_str))
      INITIALIZE g_errparam TO NULL
      LET g_errparam.code = 'adz-00701'       # 汇出 %1 成功
      LET g_errparam.replace[1] = l_str
      LET g_errparam.popup = TRUE
      CALL cl_err()
   ELSE
      IF cl_null(l_err) THEN
         LET l_err = "生成Excel模板失败，请检查 azzp661py.sh 的部署"
      END IF
      CALL cl_ask_confirm3("", l_err)
   END IF
END FUNCTION
```

> 两个注意：
> 1. `filename` 必须是**服务器路径**（`$TEMPDIR/...`），不是客户端路径；生成完再用 `FGL_PUTFILE` 下发。
> 2. JSON 是手拼的：字段名/值里出现 `"` 或 `\` 要自己转义（BDL 里写 `\"`）；中文列名一般固定，风险主要
>    在示例数据（azzp661 的做法是把 `\n` 去掉、`"` 换成 `\"`、`\` 换成 `/`）。

### 8.2 导入：上传 → 检核 → 分支 → POI 读 → 入库

```4gl
PRIVATE FUNCTION myjob_importexcel_xxx()
   DEFINE l_path, l_ts, l_base, l_xlsname, l_target, l_logname, l_logfile STRING
   DEFINE l_cmd, l_sh, l_line, l_err STRING
   DEFINE l_ch       base.Channel
   DEFINE l_obj      util.JSONObject
   DEFINE l_success, l_pass, l_ok, l_hit LIKE type_t.num5
   DEFINE l_in       InputStream
   DEFINE l_wb       XSSFWorkbook
   DEFINE l_ws       XSSFSheet
   DEFINE l_row      XSSFRow
   DEFINE l_cell     XSSFCell
   DEFINE l_r, l_c, l_col, l_last, l_start, l_cnt, l_total, l_done  INT
   DEFINE l_ids      DYNAMIC ARRAY OF STRING

   # 0) 前置校验（示例：单据必须已存在）
   IF cl_null(g_xmda_m.xmdadocno) THEN
      INITIALIZE g_errparam TO NULL
      LET g_errparam.code = 'adb-00015'
      LET g_errparam.popup = TRUE
      CALL cl_err()
      RETURN
   END IF

   # 1) 选文件 + 上传
   CALL cl_client_browse_file() RETURNING l_path
   IF cl_null(l_path) THEN
      INITIALIZE g_errparam TO NULL
      LET g_errparam.code = 'lib-00123'       # 未选择文件
      LET g_errparam.popup = TRUE
      CALL cl_err()
      RETURN
   END IF
   LET l_ts = YEAR(CURRENT) USING "####", MONTH(CURRENT) USING "&&", DAY(CURRENT) USING "&&", TIME(CURRENT)
   LET l_ts = cl_replace_str(l_ts, ":", "")
   LET l_base = "myjob_xxx_imp_", g_user CLIPPED, "_", l_ts CLIPPED
   LET l_xlsname = l_base, ".xlsx"
   LET l_target  = FGL_GETENV("TEMPDIR") CLIPPED, "/", l_xlsname
   LET l_logname = l_base, ".log"
   LET l_logfile = FGL_GETENV("TEMPDIR") CLIPPED, "/", l_logname
   IF NOT cl_client_upload_file(l_path, l_target) THEN
      INITIALIZE g_errparam TO NULL
      LET g_errparam.code = 'lib-00125'       # 文件上传失败
      LET g_errparam.extend = l_path
      LET g_errparam.popup = TRUE
      CALL cl_err()
      RETURN
   END IF

   # 2) 跑 check_data
   IF NOT cl_null(FGL_GETENV("UTL")) THEN
      LET l_sh = FGL_GETENV("UTL") CLIPPED, "/bin/azzp661py.sh"
   ELSE
      LET l_sh = "azzp661py.sh"
   END IF
   LET l_cmd = "cd ", FGL_GETENV("TEMPDIR") CLIPPED, ";", l_sh,
               " -a check_data -f ./", l_xlsname, " 2>", l_logname
   RUN l_cmd
   IF os.Path.exists(l_logfile) THEN
      LET l_ch = base.Channel.create()
      CALL l_ch.openFile(l_logfile, "r")
      WHILE l_ch.read(l_line)
         IF l_line.getIndexOf("{", 1) = 1 THEN
            TRY
               LET l_obj = util.JSONObject.parse(l_line)
               LET l_success = l_obj.get("success")
               LET l_pass    = l_obj.get("checkingPass")
               LET l_err     = l_obj.get("error")
            CATCH
            END TRY
         END IF
      END WHILE
      CALL l_ch.close()
   END IF

   # 3) 三种返回
   IF NOT l_success THEN
      IF cl_null(l_err) THEN
         LET l_err = "Excel检核失败，请检查 azzp661py.sh 的部署"
      END IF
      CALL cl_ask_confirm3("", l_err)
      RETURN
   END IF
   IF NOT l_pass THEN
      # 回传刷红文件到用户原目录（见 §7）
      LET l_path = cl_str_replace_multistr(l_path, os.Path.baseName(l_path), l_xlsname)
      CALL FGL_PUTFILE(l_target, l_path)
      LET l_err = l_err, "\n", l_path
      CALL cl_ask_confirm3("", l_err)
      RETURN
   END IF

   # 4) POI 读：第 1 页是隐藏元数据，数据页在第 2 页；按第 1 行 columnId 定位
   LET l_in = FileInputStream.create(l_target)     # 先建流（Java 调用别嵌套）
   LET l_wb = XSSFWorkbook.create(l_in)
   LET l_ws = l_wb.getSheetAt(1)
   LET l_last = l_ws.getLastRowNum()
   LET l_row = l_ws.getRow(0)
   LET l_c = l_row.getLastCellNum()
   FOR l_r = 0 TO l_c - 1
      TRY
         LET l_cell = l_row.getCell(l_r)
         LET l_ids[l_r + 1] = l_cell.getStringCellValue()
      CATCH
         LET l_ids[l_r + 1] = ""
      END TRY
   END FOR
   # 找"由此行开始输入→"所在行，兼容用户删/加示例行
   LET l_start = 6
   FOR l_r = 0 TO l_last
      LET l_hit = FALSE
      LET l_row = l_ws.getRow(l_r)
      TRY
         LET l_cell = l_row.getCell(0)
         LET l_line = l_cell.getStringCellValue()
         IF l_line.getIndexOf("由此", 1) > 0 THEN
            LET l_hit = TRUE
         END IF
      CATCH
         LET l_hit = FALSE
      END TRY
      IF l_hit THEN
         LET l_start = l_r
         EXIT FOR
      END IF
   END FOR

   # 5) 逐行入库（+ 进度条）
   LET l_total = l_last - l_start + 1
   IF l_total < 1 THEN LET l_total = 1 END IF
   LET l_done = 0
   CALL cl_progress_bar(l_total)
   CALL s_transaction_begin()
   FOR l_r = l_start TO l_last
      LET l_done = l_done + 1
      CALL cl_progress_ing("正在导入数据")

      LET l_row = l_ws.getRow(l_r)
      LET l_col = <columnId 对应的列下标> - 1
      TRY
         LET l_cell = l_row.getCell(l_col)      # ← 参数必须是变量，不能写表达式
         ...
      CATCH
      END TRY
      # INSERT ...（SQL 错就 rollback + close progress）
   END FOR
   IF l_done < l_total THEN
      CALL cl_progress_bar_close()
   END IF
   CALL s_transaction_end('Y','0')
END FUNCTION
```

### 8.3 读 Excel 的硬性写法（Genero Java 桥）

| 错误写法 | 现象 | 正确写法 |
| --- | --- | --- |
| `l_row.getCell(l_idx.seq1 - 1)` | F7 报 `function 'getCell(?)' 并不存在于 class 'org.apache.poi.xssf.usermodel.XSSFRow'` | `LET l_col = l_idx.seq1 - 1` 再 `l_row.getCell(l_col)` |
| `l_ws.getRow(l_r).getCell(0)` | 不一定报错，但建议拆开 | `LET l_row = l_ws.getRow(l_r)` 再 `l_row.getCell(0)` |
| `getSheetAt(...)` 结果赋给 `XSSFSheet` | 可以（`s_azzp661` 就这么写） | 保持 XSSF 类型变量 |

结论：**Java 调用的参数只用变量或字面量，不要放算术表达式**；一条语句只做一个 Java 调用。

### 8.4 最小案例：给订单维护的 EPI 页签做导入模板

需求：`axmt500_wf` 的 EPI信息页签（`xmdduc_t`）要能下载模板、导入明细。

- `prog=axmt500_wf`、`format=epi`、页签 `EPI信息`、示例 0 条 → **数据从第 7 行开始**；
- 6 列：

| columnId | 标题 | dataType | typeAttr | nullable | isKey |
| --- | --- | --- | --- | --- | --- |
| `xmdducseq` | 项次 | NUMBER | NUMBER(10) | false | true |
| `xmdducseq1` | 项次1 | NUMBER | NUMBER(10) | false | true |
| `xmdduc001` | 料号 | VARCHAR2 | 40 | false | false |
| `xmdduc002` | 库位 | VARCHAR2 | 40 | true | false |
| `xmdduc003` | 刻号 | VARCHAR2 | 40 | true | false |
| `xmdduc004` | 数量 | NUMBER | NUMBER(20,6) | true | false |

- 两个函数：`axmt500_wf_exportexcel_epi()`（§8.1）、`axmt500_wf_importexcel_epi()`（§8.2 + §6 + §7）；
- 实测结果：模板 6 行表头、第 7 行"由此行开始输入→"；合法行 `checkingPass=true`；
  料号 45 字 → 批注「超过字符最大长度:40, 当前长度:45」；数量 `abc` → 「不是数字」。

> 这个案例同时踩过 §8.3 的 `getCell(?)` 和 §7 的路径拼接问题，可以当回归样例。

---

## 9. 开发步骤（照 tt-dev 主线走）

> 读代码/改代码的工具用法见 **tt-dev** 技能（`tt dev open/brief/find/at/…`）。开工前先拿到
> **修改标记 `<单号>#<项次>`、工号、环境** 三样。

1. **看需求定"三件套"**：`prog`（作业编号）、`format`（格式代号，如 `standard`/`epi`）、列集合
   （字段号/中文标题/类型/必填/SCC）。有 azzp660 配置就复用 `gzan_t`；没有就查 r.t（§5 的 SQL）。
2. **建工作区**：`tt dev open <程序> --at <环境>@<企业>`，`tt dev brief` 看客制函数区。
3. **加两个函数**：
   ```powershell
   tt dev tzc newfn ws --type FUNCTION --name <程序>_exportexcel_xxx
   tt dev tzc newfn ws --type FUNCTION --name <程序>_importexcel_xxx
   tt dev tzc set ws function.xxx --file body.4gl --max-lines 400
   ```
4. **挂菜单**：在设计器里加 action（`.tgl`），在 `menu.xxx` 挂点里写
   `CALL <程序>_exportexcel_xxx()` / `CALL <程序>_importexcel_xxx()`。
   （新 action 的挂点是"模板点"，用 `tt dev tzc set ws menu.xxx` 填 `CALL` 即可。）
5. **写摘要**：`global.memo_customerization` 追加 `#<单号>#<项次> <日期> By <工号> 说明`。
6. **验证/落包/交付**：`tt dev verify` → `tt dev apply`；`tt dev update --check` 确认材料没过期；
   `tt dev deliver` 把包放进该环境的设计器工作区（`target` 就是该打开的那个文件）。
7. **上传设计器 → F7 编译 → 功能测试**（清单见 §10）。
8. 交付包是 `pkg/<程序>(c).tzc`；`deliver` 已把它复制到设计器工作区（`target`）。
   要转给别人就从 `target` 取，别再手工改包或另拷一份改了名的。

> 用 `newfn` 生成的是"裸插入点"（`.tap` 里没有 `.tgl` 槽位）。F7 编译不受影响；
> 但如果设计器走"重新产生程序"重写 `.tap`，要回归确认函数还在（`tt dev search <函数名>`）。
> 稳妥做法是让设计器用「新增函数」建同名空壳，再用 `set` 填正文。

---

## 10. 测试清单

| # | 用例 | 期望 |
| --- | --- | --- |
| 1 | 正常导出 | 客户端弹保存；打开后 6 行表头、必填黄底、SCC 说明在第 6 行 |
| 2 | 不填直接导入 | checkingPass=false；刷红文件回原目录；批注「不能为空」 |
| 3 | 字符超长（中文列） | 按 **字节** 报「超过最大bytes长度」 |
| 4 | 数字列填文字 | 「不是数字」 |
| 5 | `NUMBER(10,2)` 填 `1.234` | 「小数位数超过最大长度:2」 |
| 6 | 日期 `2026/13/45` | 「格式错误或值超过范围，期望格式:YYYY/MM/DD」 |
| 7 | SCC 列填非法值 | 「不在取值范围内:[…]」 |
| 8 | 删掉隐藏页再导入 | success=false，提示重新下载模板 |
| 9 | 加 sheet/加列 | checkingPass=false，提示未知页签/字段 |
| 10 | 合法 N 行导入 | 进度条 0→100%，库表多 N 行；重复导入撞主键（未做先删后插） |
| 11 | 空模板（0 行） | 通过检查但不入库，提示失败/无数据 |
| 12 | 5000 行压测 | 进度条流畅、无内存爆 |

---

## 11. 排错

| 现象 | 原因/解法 |
| --- | --- |
| F7：`function 'getCell(?)' 并不存在…` | Java 调用参数写了表达式；先算进变量（§8.3） |
| F7：找不到 `XSSFWorkbook` 等 | 漏 `IMPORT JAVA org.apache.poi.xssf.usermodel.*` |
| 工具总是"失败" | 看 `2>` 的 log；退出码恒 1，只认 JSON 的 `success` |
| log 里全是 `SyntaxWarning` | Python 3.8+ 的 `is ''` 警告；4GL 只解析行首 `{` |
| `没有找到该xlsx的模板元数据` | 隐藏页被删/改名，或用户拿旧文件；重新导出模板 |
| `没有找到校验规则的缓存文件` | `azzp661py.data` 被清；重新导出模板，或 check_data 加 `--json` |
| `ImportError: cannot import name 'YELLOW'` | 用了系统 openpyxl 3.1+；恢复包内 `lib/` |
| 中文变乱码/读 JSON 失败 | 进程 locale 不是 UTF-8；设 `LANG=zh_CN.UTF-8`（Windows 自测加 `PYTHONUTF8=1`） |
| `UnboundLocalError: parser` | locale 不在 7 种语系内 |
| 生成的模板没权限/写不进 | `$UTL/bin/azzp661py.data`、`$TEMPDIR` 权限；工具会 chmod 777 |
| 进度条不关/闪退 | 每条 RETURN 路径都要 `cl_progress_bar_close()`；`total` 不能为 0 |
| 回传文件路径非法 | 别 `os.Path.join(文件路径, 文件名)`；用 `cl_str_replace_multistr` 换文件名 |

---

## 12. 参考

- 现成范本：`$COM/sub/4gl/s_azzp661.4gl`（模板导出/检核/导入）、`$COM/lib/4gl/cl_progress.4gl`、`$COM/lib/4gl/cl_str.4gl`。
- 本仓库另有调研文档（可选）：`.agents/docs/t100/python-excel/`（含包源码镜像、JSON 契约、API、demo）。
- 工作区/包的操作：见 **tt-dev** 技能。
