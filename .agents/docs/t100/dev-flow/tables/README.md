# 素材底表字典（46 张）

本目录是 `tt dict r.t <表> --full --env "<测试环境>"` 输出的数据字典（JSON，UTF-8；为脱敏，命令与元数据中的环境用占位符，数据主体保留，不复现现场值），
每份含：表名/表说明/模块/类型、`字段[]`（序号、字段名、字段说明、数据类型、长度、主键、必填、备注）、
`键值[]`、`索引[]`。可用 `jq`/Python 直接解析，也可直接 `tt dict r.t <表> --env <环境> --full` 重查。

```bash
# 例：看 dzca_t 的主键与字段
jq '.data[0] | {表名, 主键: .键值, 字段: [.字段[] | {字段名, 字段说明}]}' dzca_t.json
```

## 按工具分组

### 表设计器 r.t（adzi140）

| 表 | 说明 | 主键 |
|---|---|---|
| `dzea_t` | 数据表主档（表名/说明/模块/表类型/行业/客制/签出） | `dzea001` |
| `dzeb_t` | 数据表字段档（PK/必填/属性/类型/长度/类别） | `dzeb001 + dzeb002` |
| `dzebl_t` | 字段多语言说明 | `dzebl001 + dzebl002 + dzebl003` |
| `dzec_t` | 数据表索引档 | `dzec001 + dzec002` |
| `dzed_t` | 数据表键值档（PK/FK/RK） | `dzed001 + dzed002` |
| `dzej_t` | 参数/样版（`adzi140_parameters`、字段类型映射等） | `dzej001 + dzej002` |
| `dzek_t` | 字段类别定义（共用字段组 `grpM/grpT/...`、自定义组） | `dzek001 + dzek002` |
| `dzekl_t` | 字段类别多语言说明 | `dzekl001 + dzekl002 + dzekl003` |

### 开窗 r.q（adzi210）

| 表 | 说明 | 主键 |
|---|---|---|
| `dzca_t` | 开窗数据表（单头） | `dzca001 + dzca002` |
| `dzcal_t` | 开窗说明（多语言） | `dzcal001 + dzcal002` |
| `dzcb_t` | 开窗参数 | `dzcb001 + dzcb002 + dzcb004` |
| `dzcbl_t` | 开窗参数说明 | `dzcbl001 + dzcbl002 + dzcbl003` |
| `dzcc_t` | 开窗显现设置 | `dzcc001 + dzcc002 + dzcc009` |
| `dzcf_t` | 开窗带出数据设置 | `dzcf001 + dzcf002` |
| `dzco_t` | 开窗模糊查询设置 | `dzco001 + dzco002 + dzco003` |
| `dzep_t` | 字段规格默认值（`dzep010` 显示控件、`dzep021/023`） | `dzep001 + dzep002` |
| `dzeb_t` / `dzebl_t` | 字段规格（字段名/中文名） | `dzeb001…` |
| `dzba_t` / `dzfi_t` | 程序/画面设计资料（hardcode 判定、使用中） | `dzba001…` / `dzfi001…` |
| `gzzn_t` | 模组内子作业设定（`QRY` 注册） | `gzzn001 + gzzn002` |
| `gzzq_t` | ACTION 动词多语言（azzi600 的 SCC 13/17/50 用） | `gzzq001…` |

### 校验带值 r.v（adzi220）

| 表 | 说明 | 主键 |
|---|---|---|
| `dzcd_t` | 校验带值数据表（单头：SQL/消息/型态） | `dzcd001 + dzcd002` |
| `dzcdl_t` | 校验说明（多语言） | `dzcdl001 + dzcdl002` |
| `dzce_t` | 校验参数（`dzcestus` 日期型态） | `dzce001 + dzce002 + dzce003` |
| `dzcel_t` | 校验参数说明 | `dzcel001 + dzcel002 + dzcel003` |
| `dzch_t` | 存在时的额外判断条件 | `dzch001 + dzch002 + dzch005` |

### 消息码 azzi920

| 表 | 说明 | 主键 |
|---|---|---|
| `gzze_t` | 系统信息表（编号+语言别） | `gzze001 + gzze002` |
| `gzzj_t` | 模块编号明细（`gzzj003` 归属模块） | `gzzj001…` |
| `gzzal_t` | 程序名称多语言（建议作业名） | `gzzal001 + gzzal002` |
| `gzsz_t` | 参数设置主表（`E-SYS-0001` 等） | — |

### SCC azzi600

| 表 | 说明 | 主键 |
|---|---|---|
| `gzca_t` | 系统分类码主档 | `gzca001` |
| `gzcal_t` | 主档多语言（说明/助记码） | `gzcal001 + gzcal002` |
| `gzcb_t` | 分类值（含 9 个系统应用字段） | `gzcb001 + gzcb002` |
| `gzcbl_t` | 分类值多语言（说明/助记码/应用说明） | `gzcbl001 + gzcbl002 + gzcbl003` |
| `gzcl_t` | 行业别编号区间 | `gzcl001 + gzcl002` |
| `gzcc_t` | 状态码设定（同步工具目标） | `gzcc001 + gzcc004` |

### ACC azzi650

| 表 | 说明 | 主键 |
|---|---|---|
| `gzaa_t` | 应用分类档（单头） | `gzaa001` |
| `gzaal_t` | 应用分类多语言 | `gzaal001 + gzaal002` |
| `gzac_t` | 参考字段画面设置（按语言别） | `gzac001 + gzac002` |
| `gzad_t` | 参考字段控制设置（20 位置） | `gzad001 + gzad002` |
| `gzai_t` | 客制参考字段画面设置 | `gzai001 + gzai002` |
| `gzaj_t` | 客制参考字段控制设置 | `gzaj001 + gzaj002` |
| `gzcm_t` | 应用分类码行业别分配（区间） | `gzcm001 + gzcm002` |
| `gzzz_t` | 作业编号设置（ACC 注册） | `gzzz001` |
| `gzzal_t` | 程序名称多语言（同上，复用） | `gzzal001 + gzzal002` |
| `oocq_t` | ACC 实际值（按企业） | `oocqent + oocq001 + oocq002` |
| `oocql_t` | ACC 值多语言说明 | `oocqlent + oocql001 + oocql002 + oocql003` |
| `gzzy_t` | 语系数据（语言别下拉） | `gzzy001…` |

## 备注

- `dzca_t` / `dzcd_t` 等表在标准版与客制版用 `*002`（客制否）区分两份定义，主键都含该列。
- `oocq_t` / `oocql_t` 按**企业**（`oocqent`/`oocqlent`）隔离，同一个 ACC 在不同 ENT 是不同数据集。
- 字段说明来自 `DS` schema 的数据字典；与 4GL 里的 `LIKE` 声明一致。
- 这 46 份是 2026-12-11 从 `<测试环境>` 实时查得；其它环境结构可能随版本略有差异，以现场 `tt dict r.t` 为准。
