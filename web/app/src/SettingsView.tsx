// 统一设置页:左侧四个分区的导航,右侧按分区渲染卡片。
//
// 「站点管理」环境清单 + SSH/数据库(原调试页「环境」节与原字典页「环境配置」的并集,只留一份);
// 「数据字典」查询数据源 / 源码镜像 / 数据同步;
// 「DEBUG」调试参数 / 默认环境；
// 「技能」官方技能（只读）+ 第三方技能的登记与安装；
// 「应用设置」外观 / 服务 / 运行信息。
//
// 环境清单走**共享**端点 /api/hosts(顶层,不带 API_BASE 前缀):一个进程里它是唯一的数据源
// —— config.json 的 hosts 节。合并前这份清单藏在 debug 节里
// (所以老代码收发的是整个 debug 节点),现在收发的是 hosts 节。
//
// 保存**按节提交**:设置页的各张卡片各改各的节,不拿陈旧快照覆盖对方刚改好的节
// (后端约定:PUT /api/hosts 里省略的节保持原样)。
//
// 字段级也一样:**表单里没有的键不必回传**,后端会从旧配置原样补回(`putSection`)——
// 这条是 2026-10-15 补上的,它之前是"整节替换 + 每个字段 omitempty = 省略一个键就删掉它",
// 于是 `debug.aiTakeover`、`query.limit` 这种"后端有、界面没有"的字段每次保存都被静默抹掉。
// 现在两端各有一道:后端补回缺席的键,前端也**只提交自己管得着的**字段(不再把读到的
// 一整套默认值写回去 —— 那会在配置里凭空写出 `termWidth: 200` 这种用户从没设过的值)。
import { type ChangeEvent, type DragEvent, useCallback, useEffect, useMemo, useRef, useState } from 'react'
import {
  AlertCircle, CheckCircle2, Copy, Download, Eye, EyeOff,
  FolderOpen, Monitor, Plus, RefreshCw, Search, Sun, Moon,
  SquareArrowOutUpRight, SquareArrowRightEnter,
  Terminal, Trash2, Upload, Zap,
} from 'lucide-react'
import {
  api, type ConfigMeta, type ConfigStatus, type DBSyncJob, type DBSyncResp,
  type DiscoveredEnv,
  type HostsDb, type HostsEnt, type HostsPatch, type HostsSsh, type HostsView, type MirrorJob, type MirrorResp,
  type SiteImportItem, type UpdateState,
} from './api'
import {
  Button, CellInput, CELL_EDITING, Input, Table, TableBody, TableCell, TABLE_FRAME, TableHead, TableHeader, TableRow,
} from '../../shared/ui'
import {
  Accordion, AccordionChevron, AccordionContent, AccordionItem, AccordionTrigger,
  AlertDialog, AlertDialogAction, AlertDialogCancel, AlertDialogContent,
  AlertDialogDescription, AlertDialogFooter, AlertDialogHeader, AlertDialogTitle,
  Checkbox,
  Dialog, DialogContent, DialogDescription, DialogFooter, DialogHeader, DialogTitle,
  Select, SelectContent, SelectItem, SelectTrigger, SelectValue,
  Tabs, TabsContent, TabsList, TabsTrigger,
} from '../../shared/ui-radix'
import { Card, Field, InfoRow, SectionTitle, SettingRow } from '../../shared/settings'
import { JobProgress } from './JobProgress'
import { PluginsSettings } from './PluginsSettings'
import { DevDataCard } from './DevDataCard'
import { PluginSettingsSections } from './pluginRuntime/SlotHost'
import { SkillsView } from './SkillsView'
import { useToast } from './toast'
import { useStore, type ThemeMode } from './store'
import { cn } from '../../shared/utils'
import { fmtBytes, fmtRate, mirrorCells, mirrorPct, pushSample, rateOf, type Sample } from './progress'
import { SETTINGS_SECTIONS, parseRoute, settingsHash } from './routing'

// ---------- 表单模型 ----------

interface SshDb {
  type: string // oracle | kingbase
  host: string
  port: number
  service: string // oracle: SERVICE_NAME
  database: string // kingbase: 库名
  accounts: { account: string; password: string }[]
  // 是否允许 AI 执行只读 SQL(排查业务数据)。undefined = 未配置 = 开启;
  // 显式 false 才关。**载入/保存都必须带上它** —— 否则在设置页点一次保存,
  // 这个开关就被静默抹掉、悄悄变回开启(我实现时实测过)。
  readonlySql?: boolean
  // SSH 隧道(手工写在 config.json、表单不编辑;保存由后端 preserveUngovernedFields 保留)。
  // 载入时要带出来 ——「测试连接」必须带上它,否则测的是本机直连那条走不通的链路。
  viaSsh?: {
    host: string; port?: number; user: string; password?: string
    bindPort?: number; remoteHost?: string; remotePort?: number
  }
}

interface SshItem {
  name: string
  host: string
  port: number
  user: string
  password: string
  zone: string
  // ENT 清单（只读）：由「ENT」页签的“从服务器刷新”写入配置，不提供手工维护。
  ents?: HostsEnt[]
  entsSyncedAt?: string
  // workspace 该环境的 .tzs 工作区（含 mta/ 的目录，绝对路径）。
  // 与 launchArgs / watchdogSeconds 不同：它是**必填**的（引擎的默认工作区是真实客户目录），
  // 而且只有环境级这一份 —— 切环境就该跟着换工作区。
  workspace: string
  // 该环境自己的源码镜像目录；空 = 使用全局 mirror.dir/<环境名>。
  mirrorDir: string
  // 该环境自己的本地字典库目录；空 = 使用全局 dict.dir。
  dictDir: string
  db: SshDb | null
}

// debug 节的表单。只放**这一页真的有控件**的字段（目前只有停站看门狗）。
//
// 刻意不做成"与 DebugSettings 一一对应的全集"：那种平行名单要么漏字段（保存一次就丢一个）、
// 要么把读到的默认值原样写回（凭空在配置里写出用户没设过的键）。缺席的键由服务端
// `putSection` 从旧配置补回 —— 保住配置这件事只有一处实现。
interface DebugForm {
  watchdogSeconds: number
}

interface DictForm {
  /** '' = 在线 | 'local:<环境>' = 该环境的本地 SQLite | 环境名 = 固定走该环境的在线库。 */
  querySource: string
  mirrorDir: string
  // 刻意没有 mirror.tmpDir（服务器侧临时目录）：它是"出问题时才需要换一个落点"的运维旋钮，
  // 缺省 ${TMPDIR:-/tmp} 已经适用于所有正常环境，摆在这里只会让每台机器的人都得先判断一次。
  // 真需要改的（/tmp 分区太小、要落到数据盘）手改 config.json 或用 `tt file mirror --tmp`。
  // 因为这一页不再发这个键，服务端 putSection 会把已有值原样保留 —— 手配过的不会被保存抹掉。
  // dictDir 本地字典库根目录；空 = 缺省 <数据目录>/dict
  dictDir: string
  // 刻意没有 syncTarget:字典库按环境分文件,位置由服务端算;卡片里只读显示库目录。
  // **不要**为了"完整性"把它加回来再原样回传 —— 那等于把一个不展示的键交给这一页写。
}

/** 可自动保存的配置节。脏标记与提交范围都按它划分。 */
type ConfigKey = 'hosts' | 'debug' | 'listen' | 'query' | 'mirror' | 'dict'

// 主题切换卡片(shadcn 主题切换卡样式):三张卡各带一张迷你界面预览,选中卡描边+底色高亮。
const THEME_OPTIONS: { value: ThemeMode; label: string; icon: typeof Sun }[] = [
  { value: 'light', label: '亮色', icon: Sun },
  { value: 'dark', label: '暗色', icon: Moon },
  { value: 'system', label: '跟随系统', icon: Monitor },
]

// 外观选择:三张卡片,每张只有图标 + 名称。
//
// 原先每张卡里还画了一个"迷你界面"缩略图(左栏条 + 内容块,用被预览主题的配色)。
// 删掉的理由:那点 40px 高的示意既画不清主题差别(靠的是三块色块),又占掉了卡片
// 一半的高度;而"亮色/暗色/跟随系统"这三个词本身没有任何歧义,图标也一眼能认。
// 简化之后一行内三张卡更紧凑,选中的那档也只用一个边框 + 底色表达。
function ThemeCards({ value, onChange }: { value: ThemeMode; onChange: (t: ThemeMode) => void }) {
  return (
    <div className="grid max-w-md grid-cols-3 gap-2">
      {THEME_OPTIONS.map((o) => {
        const Icon = o.icon
        const active = value === o.value
        return (
          <button
            key={o.value}
            type="button"
            aria-pressed={active}
            title={`切换到「${o.label}」`}
            onClick={() => onChange(o.value)}
            className={cn('flex items-center justify-center gap-1.5 rounded-ui border px-3 py-2 text-xs transition-colors',
              active ? 'border-foreground/50 bg-accent/60 text-foreground' : 'border-border text-muted-foreground hover:bg-accent/40 hover:text-foreground')}
          >
            <Icon className="h-3.5 w-3.5 shrink-0" />
            {o.label}
          </button>
        )
      })}
    </div>
  )
}

/**
 * 传输速度:按最近 5 秒的字节差算(实现见 progress.ts 的 pushSample / rateOf)。
 *
 * 只在**下载阶段**采样:打包阶段的"字节"是服务器上归档文件的增长量,拿它算速度
 * 得到的是打包速率,不是用户要看的下载速度 —— 那一阶段干脆不显示速度。
 * key 变了(换环境 / 换阶段 / 换一次任务)就重新开窗,不把上一次的采样混进来。
 */
function useTransferRate(key: string, bytes: number, active: boolean): number {
  const samples = useRef<Sample[]>([])
  const lastKey = useRef('')
  return useMemo(() => {
    if (lastKey.current !== key) {
      lastKey.current = key
      samples.current = []
    }
    if (!active) return 0
    samples.current = pushSample(samples.current, bytes, Date.now())
    return rateOf(samples.current)
  }, [key, bytes, active])
}

// 阶段标签与字节格式化:原先在字典页的两个视图里,随功能一起搬进来。
const MIRROR_PHASE: Record<string, string> = {
  connect: '连接服务器…', probe: '探测 T100 目录…', pack: '服务器打包…',
  download: '下载并解压…', done: '完成', error: '失败',
}
const SYNC_PHASE: Record<string, string> = {
  open: '连接远程数据库…', table: '拉取数据表…', index: '创建主键索引…',
  replace: '替换本地数据库…', done: '完成', error: '失败',
}
/**
 * 表格里的「状态」格:同一时刻只可能有一个环境在跑(后端一次只跑一个动作),
 * 所以正在跑的那个显示阶段与进度,其余显示空闲词(已有镜像 / 未拉取…) ——
 * 于是"哪个环境在忙、忙到哪一步"一眼能落在具体那一行上,不用去别处找进度条。
 */
function EnvStatus({ busy, running, idle, error }: {
  busy: boolean; running: boolean; idle: string; error?: string
}) {
  if (!busy) return <span className="text-[11px] text-muted-foreground">{idle}</span>
  return (
    <span className={cn('flex items-center gap-1 text-[11px]',
      error ? 'text-red-600 dark:text-red-400' : 'text-foreground')}>
      {running
        ? <RefreshCw className="h-3 w-3 shrink-0 animate-spin" />
        : error
          ? <AlertCircle className="h-3 w-3 shrink-0" />
          : <CheckCircle2 className="h-3 w-3 shrink-0 text-emerald-600 dark:text-emerald-400" />}
      {error || idle}
    </span>
  )
}

// 设置控件的统一尺寸。w-full 是必须的:控件都住在「说明 + 控件」这一列里,
// 不写宽度时它们靠 flex 默认的 align-items:stretch 撑满,而 SelectTrigger 自带 w-full、
// Input 却只有 hidden 的块级宽度 —— 两种来源不一样,换一次外层布局就会一部分宽一部分窄。
// 显式写死 w-full,控件宽度就只由那一列决定。
const input = 'h-7 w-full min-w-0 text-xs'

const blankDb = (): SshDb => ({ type: 'oracle', host: '', port: 1521, service: 'topprd', database: '', accounts: [] })
// 新增环境默认带三个常用账号(账号=密码),省去手工录入
const defaultAccounts = () => ['ds', 'dsdata', 'dsdemo'].map((a) => ({ account: a, password: a }))
// 新增环境用的空档:登录区域默认 1、服务名默认 topprd —— 都是现场最常见的取值,
// 先填上能省掉每次手敲(不对再改)。注意 service 是**真值**不是占位符:
// placeholder 在框里是灰字、不会被提交,而这里要的是"保存下去就是它"。
const blankSsh = (): SshItem => ({
  name: '', host: '', port: 22, user: '', password: '', zone: '1', workspace: '', mirrorDir: '', dictDir: '',
  db: { ...blankDb(), accounts: defaultAccounts() },
})

// ---------- 表单 ↔ 配置节的互转 ----------

/**
 * 环境清单 → hosts 节。**整节提交**,所以这里必须给出完整的 sshs 列表。
 *
 * 仍未覆盖的字段:`hosts.sshs[].launchArgs` / `watchdogSeconds`(每环境的调试覆盖项,
 * 本页不暴露)。它们由服务端的保留机制补回(见 internal/web 的 preserveUngovernedFields)。
 * 而 `workspace` 是这一页管得着的(表单里有输入框) —— 不要把它当成"未覆盖"加进那份保留名单,
 * 否则用户清空它时会被静默补回。
 *
 * 名字留空会被补成 `host-zone`(sshName 的口径,列表上显示的也是它):对**新环境**是省事,
 * 对**已有环境**等于改名 —— 服务端把"改名"判成搬家(录像跟着走、身份里的环境名一起改),
 * 不再当成"环境被删掉"去级联清库(见 internal/web 的 diffEnvs 与 Library.RenameEnv)。
 */
function hostsPatchOf(list: SshItem[]) {
  const sshsOut: HostsSsh[] = list.filter((x) => x.host).map((x) => {
    const o: HostsSsh = {
      name: x.name || `${x.host}-${x.zone}`.replace(/-$/, ''),
      host: x.host, port: x.port || 22, user: x.user, password: x.password,
    }
    if (x.zone.trim()) o.zone = x.zone.trim()
    // 企业编号(topent)不再写进环境配置 —— 该字段已整体移除,ENT 每次显式给。
    // 工作区：留空就是没配（不写这个键），与服务端“环境级没有兜底”一致。
    if (x.workspace.trim()) o.workspace = x.workspace.trim()
    // 环境自己的镜像目录：留空不写，后端回退到全局 mirror.dir/<环境名>。
    if (x.mirrorDir.trim()) o.mirrorDir = x.mirrorDir.trim()
    // 环境自己的库目录：留空不写，后端回退到全局 dict.dir（再回退数据目录/dict）。
    if (x.dictDir.trim()) o.dictDir = x.dictDir.trim()
    // ENT 清单原样带回：hosts 是整节提交的，这里漏了 → 改一次密码就把清单抹了。
    if (x.ents && x.ents.length) o.ents = x.ents.map((e) => ({ ent: e.ent, account: e.account, password: e.password }))
    if (x.entsSyncedAt) o.entsSyncedAt = x.entsSyncedAt
    if (x.db) {
      const db: HostsDb = { type: x.db.type || 'oracle', host: x.db.host.trim(), port: x.db.port || 0 }
      if (x.db.type === 'oracle') { if (x.db.service.trim()) db.service = x.db.service.trim() }
      else { if (x.db.database.trim()) db.database = x.db.database.trim() }
      const accounts = x.db.accounts.map((a) => ({ account: a.account.trim(), password: a.password })).filter((a) => a.account)
      if (accounts.length) db.accounts = accounts
      // 只有"显式关掉"才写:没配 = 默认开启,不必往 JSON 里塞一堆 true
      if (x.db.readonlySql === false) db.readonlySql = false
      o.db = db
    }
    return o
  })
  // 只有一个键了:activeEnv(默认环境)已整体移除,不再需要原样回传/顺延。
  return { sshs: sshsOut }
}

/**
 * debug 节 → 只带**这一页管得着**的键（目前只有停站看门狗）。
 *
 * 为什么现在敢只发一个键：后端 `putSection` 会把"本次没提交的键"从旧配置原样补回
 * （`debug.aiTakeover` / `query.limit` / `fglserver` / `persistBreakpoints` 都是这么保住的）。
 *
 * 老做法（把读到的整套值原样回传）有两个毛病，实测都踩到了：
 *   - **凭空写入**：配置里本来没有 `termWidth`，表单读到内置默认 200，保存一次就把它写死进
 *     config.json —— 用户从没设过这个值，却从此跟着他走（以后改内置默认值也带不动它）；
 *   - **漏一个键就丢一个字段**：`aiTakeover` 是后加的，名单没跟上，于是保存 DEBUG 卡片
 *     就把它删了（新建调试会话不再默认协作模式）。名单式回传天生跟不上 schema 的变化。
 * 现在把"保住没提交的键"这件事交给后端一处做，前端不再维护一份平行的字段名单。
 */
function debugPatchOf(d: DebugForm): NonNullable<HostsPatch['debug']> {
  const out: NonNullable<HostsPatch['debug']> = {}
  // 只有看门狗还在界面上（见「调试参数」卡片）
  if (d.watchdogSeconds) out.watchdogSeconds = d.watchdogSeconds
  return out
}

/**
 * 配置 → 环境表单。**只有这一处实现**：读设置时用它，保存成功后的回读也用它。
 *
 * 为什么保存后要回读：本地那份是"提交前的意图"，服务端返回的才是"存下来的事实"
 * （名字会被补成 host-zone、没填主机的条目根本不会存进去）。原来保存后只把名字 map 一遍，
 * 于是"界面列着、配置里没有"的幽灵行、以及"删掉最后一个环境后下标越界、整张表单与保存
 * 按钮一起消失"都能发生（实测，2026-10-15）。
 */
function sshsFormOf(c: HostsView): SshItem[] {
  return (c.sshs || []).map(sshItemOf)
}

// sshItemOf 把配置里的一个站点转成表单形状。
//
// 单独抽出来是因为「从 JSON 导入」也要走它:导入进来的必须和手填/设计器导入的
// 变成**同一种** SshItem,后面才共用同一条保存路径(hostsPatchOf)。
function sshItemOf(e: HostsSsh): SshItem {
  const d = e.db
  return {
    name: e.name || '', host: e.host || '', port: e.port || 22, user: e.user || '', password: e.password || '',
    zone: e.zone || '',
    workspace: e.workspace || '',
    mirrorDir: e.mirrorDir || '',
    dictDir: e.dictDir || '',
    // ENT 清单必须跟着表单走：hosts 是整节提交的，表单里没有它 = 保存一次就抹掉。
    ents: (e.ents || []).map((x) => ({ ent: x.ent, account: x.account, password: x.password })),
    entsSyncedAt: e.entsSyncedAt || '',
    db: d ? {
      type: d.type || 'oracle', host: d.host || '', port: d.port || 0,
      service: d.service || '', database: d.database || '',
      accounts: (d.accounts || []).map((a) => ({ account: a.account || '', password: a.password || '' })),
      readonlySql: d.readonlySql === false ? false : undefined,
      // 隧道配置必须跟着表单走:表单不编辑它,但「测试连接」要用它。
      // 漏了这一行,状态里就没有 viaSsh,测试照旧打本机直连(超时),
      // 而保存时后端 preserveUngovernedFields 又把文件里的那份留着 ——
      // 于是"文件里明明有隧道、界面上就是测不通",极难自查。
      viaSsh: d.viaSsh,
    } : null,
  }
}

// 没有 `onBack` / `backLabel` 了（用户 2026-10-16 要求去掉那个「返回「返回」按钮）：
// 设置页的出口只有左侧那一列视图图标。原来那个按钮的用意是"设置页不渲染右侧那四个依赖会话
// 的图标，得给一条回程路" —— 但设置是"先配环境"的地方，它不该猜你想回哪一件活儿。
export function SettingsView() {
  const section = useStore((s) => s.settingsSection)
  const setSection = useStore((s) => s.setSettingsSection)
  const theme = useStore((s) => s.theme)
  const setTheme = useStore((s) => s.setTheme)
  // 本页所有"动作结果"都从这里出去(见 toast.tsx 的判据)。原先它们是内联在各张卡片里的
  // 彩色段落 —— 出现/消失会顶动卡片高度,而这一页卡片多、表格多,串动尤其明显。
  const toast = useToast()

  const [envTab, setEnvTab] = useState<'ssh' | 'db' | 'ents'>('ssh')
  // 读配置失败的原因（非空 = 这一页要显示失败态而不是"加载配置中…"）。
  const [loadErr, setLoadErr] = useState('')
  const [cfg, setCfg] = useState<HostsView | null>(null)
  const [sshs, setSshs] = useState<SshItem[]>([])
  const [dbg, setDbg] = useState<DebugForm>({ watchdogSeconds: 0 })
  const [dict, setDict] = useState<DictForm>({ querySource: '', mirrorDir: '', dictDir: '' })
  const [listen, setListen] = useState('')
  // 派生状态(路径存不存在只有服务端算得出来)与配置元信息,以及 PATH 安装状态
  const [status, setStatus] = useState<ConfigStatus | null>(null)
  const [meta, setMeta] = useState<ConfigMeta | null>(null)
  const [installBusy, setInstallBusy] = useState(false)
  const [cacheBusy, setCacheBusy] = useState(false)
  // tt 自身的更新:状态靠 /api/update 读(不联网),查/装都是人去点才动作
  const [upd, setUpd] = useState<UpdateState | null>(null)
  const [updBusy, setUpdBusy] = useState('')
  // 源码镜像 / 字典同步的运行态:它们是**动作**(长跑任务 + 进度),不再是独立页面,
  // 就住在「数据字典」分区的对应卡片里。目标环境不再是这里的一份 state ——
  // 它由表格里被点的那一行给出(原先那份 state 只是"下拉里选中的那个",改成表格后没有了)。
  const [mirror, setMirror] = useState<MirrorResp | null>(null)
  const [sync, setSync] = useState<DBSyncResp | null>(null)
  const [opBusy, setOpBusy] = useState('')
  // 进度卡片的"收起"状态：记的是**这一次任务**的标识（环境 + 开始时间）。
  // 收起后卡片不再出现，但数据照旧在；下一次拉取/同步开始时标识变了，卡片自己回来。
  const [closedMirrorJob, setClosedMirrorJob] = useState('')
  const [closedSyncJob, setClosedSyncJob] = useState('')
  const mirrorJobKey = mirror?.job ? `${mirror.job.env}|${mirror.job.startedAt || ''}` : ''
  const syncJobKey = sync?.job ? `${sync.job.env}|${sync.job.startedAt || ''}` : ''
  // 下载速度：客户端按最近 5 秒的字节差算（见 progress.ts）。打包阶段不采样也不显示。
  const mirrorRate = useTransferRate(
    `${mirrorJobKey}|${mirror?.job?.phase || ''}`,
    mirror?.job?.bytes || 0,
    !!mirror?.job?.running && mirror?.job?.phase === 'download',
  )
  // 系统目录选择器开着时禁用入口，避免重复请求。
  const [pickingDir, setPickingDir] = useState(false)
  const chooseDir = async (initial: string, title: string): Promise<string | null> => {
    if (pickingDir) return null
    setPickingDir(true)
    try {
      const r = await api.pickDir(initial, title)
      return !r.canceled && r.path ? r.path : null
    } catch (ex: any) {
      toast.error('打开目录选择器失败', { description: ex?.message || String(ex) })
      return null
    } finally {
      setPickingDir(false)
    }
  }

  // 源码镜像 / 字典同步等长跑动作的结果,统一走 toast(见 toast.tsx 的判据):
  // 失败原来是一段内联在卡片里的红字 —— 它出现/消失会顶动卡片高度,
  // 而这段话往往很长(带原因与下一步),内联时还会把下面的表格挤下去。

  // 需要二次确认的动作(全量拉取 / 开始同步 / 升级 tt)。
  // 这几个动作原先用 window.confirm:它是浏览器原生弹窗,样式与本界面无关、
  // 在 iframe/无头环境里还会被直接拦掉(拦掉时返回值按"取消"算,点了没反应还没提示)。
  // 统一改成与「删除环境」同一套 AlertDialog:文案里带上会被影响的环境与路径,
  // 确认按钮的文字按动作给(不是笼统的"确定")。
  const [ask, setAsk] = useState<{
    title: string; desc: string; confirmText: string; run: () => void
  } | null>(null)

  const [selSsh, setSelSsh] = useState(0)
  const [saveState, setSaveState] = useState<'idle' | 'saving' | 'saved'>('idle')
  // 脏标记按**配置节**记。保存时只提交改过的节 —— 设置页的各张卡片共用 /api/hosts,
  // 把没改的节一起发过去就是用陈旧快照覆盖别张卡片刚改好的节。
  const dirtyRef = useRef<Record<ConfigKey, boolean>>({
    hosts: false, debug: false, listen: false, query: false, mirror: false, dict: false,
  })
  // 基线:上一次读到 / 保存成功时那一节的表单值(序列化后的样子)。
  //
  // 为什么要基线:只记"碰过没有"的话,改一下再改回原值仍然显示"有未保存的修改"、
  // 还常驻一个保存控件(实测)。脏 = **碰过 且 现在的值与基线不同**。
  // 判断放在渲染期算(而不是 onChange 里同步算):onChange 里此刻的 state 还是更新前那份,
  // 差一拍会让"改回原值"晚一步才认出来。
  const baselineRef = useRef<Partial<Record<ConfigKey, string>>>({})
  // 自动保存要在**最新一份表单**上算；setState 之后同一次事件里读到的还是旧值，
  // 所以每次渲染都把 ref 对齐。保存动作在 500ms 之后执行，读这里就是用户最后看到的那份。
  const formsRef = useRef({ sshs, dbg, dict, listen })
  formsRef.current = { sshs, dbg, dict, listen }
  const saveChainRef = useRef<Promise<void>>(Promise.resolve())
  const sectionSnapOf = (k: ConfigKey, f: { sshs: SshItem[]; dbg: DebugForm; dict: DictForm; listen: string }): string => JSON.stringify(
    k === 'hosts' ? hostsPatchOf(f.sshs)
      : k === 'debug' ? debugPatchOf(f.dbg)
        : k === 'listen' ? f.listen.trim()
          : k === 'query' ? { source: f.dict.querySource }
            : k === 'mirror' ? { dir: f.dict.mirrorDir.trim() }
                : { dir: f.dict.dictDir.trim() })
  const sectionSnap = (k: ConfigKey): string => sectionSnapOf(k, formsRef.current)
  const dirtyRefAny = () => (Object.keys(dirtyRef.current) as ConfigKey[])
    .some((k) => dirtyRef.current[k] && sectionSnap(k) !== baselineRef.current[k])
  const markDirty = (...keys: ConfigKey[]) => {
    keys.forEach((k) => { dirtyRef.current[k] = true })
  }
  // 基线对齐**要等 state 落地之后**：在 setX 之后立刻算，读到的还是更新前那一份（差一拍），
  // 结果是"刚读到配置就显示有未保存的修改"。所以这里只记下"要对齐哪几节"并递增一个计数，
  // 由下面那条 effect 在提交之后把基线对齐到当下。
  const resyncKeysRef = useRef<ConfigKey[] | null>(null)
  const [syncTick, setSyncTick] = useState(0)
  const cleanDirty = (keys?: ConfigKey[]) => {
    resyncKeysRef.current = keys ?? null
    setSyncTick((t) => t + 1)
  }
  useEffect(() => {
    const ks = resyncKeysRef.current ?? (Object.keys(dirtyRef.current) as ConfigKey[])
    ks.forEach((k) => { dirtyRef.current[k] = false; baselineRef.current[k] = sectionSnap(k) })
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [syncTick])
  const isDirty = (...keys: ConfigKey[]) =>
    keys.some((k) => dirtyRef.current[k] && sectionSnap(k) !== baselineRef.current[k])

  const [showPwd, setShowPwd] = useState(false)
  // 「ENT」页签的同步状态（连库读 gzou_t 并写回配置；唯一会改动清单的入口）
  const [entsBusy, setEntsBusy] = useState(false)
  // 数据库页操作状态。accProbe 只记"哪一行、什么状态"用于行内图标;
  // 具体文案走 toast(见 verifyAcct)。
  const [busy, setBusy] = useState<string>('')
  const [accProbe, setAccProbe] = useState<{ i: number; state: 'testing' | 'ok' | 'err' } | null>(null)
  const [addAcct, setAddAcct] = useState({ account: '', password: '' })
  const [delTarget, setDelTarget] = useState<number | null>(null) // 待删除环境的下标(弹窗确认)

  const sshName = (e: SshItem) => e.name || `${e.host}-${e.zone}`.replace(/-$/, '')

  const loadSettings = useCallback(() => {
    api.settings().then((c) => {
      setCfg(c)
      setSshs(sshsFormOf(c))
      // 只读这一页真的有的那个字段。其余 debug 键（aiTakeover / fglserver / persistBreakpoints…）
      // 界面没有控件，也就**不必读进来再回传** —— 服务端 putSection 会从旧配置原样补回。
      setDbg({ watchdogSeconds: c.debug?.watchdogSeconds || 0 })
      setDict({
        querySource: c.query?.source === 'auto' ? '' : (c.query?.source || ''),
        mirrorDir: c.mirror?.dir || '',
        dictDir: c.dict?.dir || '',
      })
      setListen(c.listen || '')
      setLoadErr('')
      cleanDirty()
    }).catch((e) => {
      // 读不到配置要**留在界面上**（loadErr），不能只发一条会自己消失的 toast：
      // 那会让人永远停在"加载配置中…"，看着像还在读，其实早就失败了（实测）。
      setLoadErr(e?.message || String(e))
      toast.error('读取配置失败', { description: e?.message || String(e) })
    })
    // 派生状态与元信息:取不到不影响主流程(它们在卡片里只是提示)
    void api.configStatus().then(setStatus).catch(() => { /* 静默:提示性信息 */ })
    void api.configMeta().then(setMeta).catch(() => { /* 静默:提示性信息 */ })
    // 更新状态同样是不联网的读端点(检查结论来自缓存)
    void api.updateState().then(setUpd).catch(() => { /* 静默:提示性信息 */ })
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [])

  useEffect(() => { loadSettings() }, [loadSettings])
  const anyDirty = dirtyRefAny()
  const view = useStore((s) => s.view)

  // 本页被 keep-alive 常驻挂载(切走只是 display:none),所以**不能轮询** ——
  // 改为"每次切回本页、且没有未保存修改时"回读一次,拿别处(命令行)改过的值。
  // 初值取"挂载那一刻可不可见":本页是 store 的初始视图,若从 false 起步,第一条 effect
  // 已经拉过一次 /api/hosts,这一条又会把同一次挂载当成"刚从别处切回来"再拉一次
  // （CDP 抓到两次同源调用，实测）。判据是"可见性**变化**"，不是"现在可见"。
  const visibleRef = useRef(view === 'settings')
  useEffect(() => {
    const visible = view === 'settings'
    if (visible && !visibleRef.current && !dirtyRefAny()) void loadSettings()
    visibleRef.current = visible
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [view])

  // 分区变化 → 同步到 URL 片段(用 replace 而不是 push:否则浏览器后退会一格一格走遍所有分区)
  //
  // 首跑要**让一次**:本页是 store 的初始视图,于是它比 App 那条深链接解析**先挂载**,
  // 而 React 的子 effect 先于父 effect 跑 —— 无条件写片段会把 `#wslogs`/
  // `#settings/data-dict` 覆盖成 `#settings/sites`,深链接等于全废(实测三个都落回站点管理)。
  // 所以片段已经指着某个视图(含设置页的分区)时,这次一个字都不写;往后换分区照旧同步。
  const hashSyncedRef = useRef(false)
  useEffect(() => {
    const want = settingsHash(section)
    if (!hashSyncedRef.current) {
      hashSyncedRef.current = true
      if (parseRoute(window.location.hash).kind !== 'home') return
    }
    if (window.location.hash !== want) window.history.replaceState(null, '', want)
  }, [section])

  // ---- 自动保存：按节提交；keys 指明这次要提交哪些节 ----
  //
  // 提交环境清单前先拦一道**只有前端才看得见**的事：`hostsPatchOf` 是整节提交，它会
  // `filter(x => x.host)` 掉没有服务器地址的条目 —— 于是界面照旧列着它、还显示"已保存 ✓"，
  // 而配置里根本没有它（用户以为存上了）。服务端见不到这类条目（上一步就被滤掉了），
  // 所以后端那些"缺少服务器地址"的校验永远不会响。返回 null = 可以保存。
  const hostsSaveBlocker = (list: SshItem[]): string | null => {
    for (let i = 0; i < list.length; i++) {
      if (!list[i].host.trim()) {
        const who = list[i].name.trim() || sshName(list[i]) || '还没填名字'
        return `第 ${i + 1} 个环境（${who}）没有服务器地址：没有地址的环境不会被保存，` +
          `界面会照旧列着它 —— 那是个假象。填上地址，或先把它删掉。`
      }
    }
    return null
  }

  const save = async (requested: ConfigKey[], list?: SshItem[]): Promise<void> => {
    if (!cfg) return
    const forms = formsRef.current
    // 排队期间可能已经被前一次保存清掉；只提交仍然有差异的节，避免重复 PUT。
    const keys = requested.filter((k) => dirtyRef.current[k] && sectionSnapOf(k, forms) !== baselineRef.current[k])
    if (keys.length === 0) return
    const hostsList = list || forms.sshs
    const sent: Partial<Record<ConfigKey, string>> = {}
    keys.forEach((k) => { sent[k] = sectionSnapOf(k, forms) })
    if (keys.includes('hosts')) sent.hosts = JSON.stringify(hostsPatchOf(hostsList))
    const body: HostsPatch = {}
    if (keys.includes('hosts')) {
      const blocker = hostsSaveBlocker(hostsList)
      if (blocker) {
        toast.error('保存失败', { description: blocker, duration: 0 })
        return
      }
      body.hosts = hostsPatchOf(hostsList)
    }
    if (keys.includes('debug')) body.debug = debugPatchOf(forms.dbg)
    if (keys.includes('listen')) body.listen = forms.listen.trim()
    if (keys.includes('query')) body.query = { source: forms.dict.querySource }
    if (keys.includes('mirror')) body.mirror = { dir: forms.dict.mirrorDir.trim() }
    if (keys.includes('dict')) body.dict = { dir: forms.dict.dictDir.trim() }

    try {
      const next = await api.saveSettings(body)
      setCfg(next)
      if (keys.includes('hosts')) {
        const serverList = sshsFormOf(next)
        const sentHosts = sent.hosts || ''
        const nowHosts = JSON.stringify(hostsPatchOf(formsRef.current.sshs))
        if (nowHosts === sentHosts) {
          const keepName = formsRef.current.sshs[selSsh] ? sshName(formsRef.current.sshs[selSsh]) : ''
          const same = serverList.findIndex((x) => sshName(x) === keepName)
          setSshs(serverList)
          formsRef.current = { ...formsRef.current, sshs: serverList }
          setSelSsh(same >= 0 ? same : Math.min(selSsh, Math.max(0, serverList.length - 1)))
          baselineRef.current.hosts = JSON.stringify(hostsPatchOf(serverList))
          dirtyRef.current.hosts = false
        } else {
          // 保存期间用户又改了：服务端那份不能回灌，保留本地并等下一次自动保存。
          baselineRef.current.hosts = sentHosts
          dirtyRef.current.hosts = true
        }
      }
      keys.filter((k) => k !== 'hosts').forEach((k) => {
        baselineRef.current[k] = sent[k]
        dirtyRef.current[k] = sectionSnapOf(k, formsRef.current) !== sent[k]
      })

      // 镜像目录保存后立刻回读：表格里的实际路径/基线随之更新，
      // 不要让用户点拉取时还用着保存前的旧路径。
      if (keys.includes('hosts') || keys.includes('mirror')) {
        void api.mirror().then(setMirror).catch(() => { /* 提示性信息，失败不打断保存 */ })
      }
      void api.configStatus().then(setStatus).catch(() => {})
    } catch (ex: any) {

      toast.error('保存失败', { description: ex?.message || String(ex), duration: 0 })
    }
  }

  // 所有自动保存串行：同一次输入风暴只留最后一次，且不会两个 PUT 互相覆盖。
  const enqueueSave = (keys: ConfigKey[], list?: SshItem[]): Promise<void> => {
    const run = saveChainRef.current.then(() => save(keys, list))
    saveChainRef.current = run.catch(() => {})
    return run
  }

  const dirtyKeys = (): ConfigKey[] =>
    (Object.keys(dirtyRef.current) as ConfigKey[])
      .filter((k) => dirtyRef.current[k] && sectionSnap(k) !== baselineRef.current[k])

  // 自动保存：任何表单变化后 500ms 合并提交；保存期间的新改动排进同一条链。
  useEffect(() => {
    if (!cfg) return
    // 新加的空环境没有 host：先不自动保存（也没有必要每 500ms 弹一次“没有服务器地址”），
    // 等用户填上地址再走；显式的 ENT 同步/删除仍会经过 save 的校验并给出提示。
    const keys = dirtyKeys().filter((k) => !(k === 'hosts' && sshs.some((x) => !x.host.trim())))
    if (keys.length === 0) return
    const t = window.setTimeout(() => { void enqueueSave(keys) }, 500)
    return () => window.clearTimeout(t)
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [sshs, dbg, dict, listen, cfg])

  // ENT 同步会重读配置：先把当前（可能是新建、还没保存的）环境落盘。
  const flushHosts = async (): Promise<boolean> => {
    await saveChainRef.current
    if (dirtyRef.current.hosts && sectionSnap('hosts') !== baselineRef.current.hosts) {
      await enqueueSave(['hosts'])
      await saveChainRef.current
    }
    return !dirtyRef.current.hosts || sectionSnap('hosts') === baselineRef.current.hosts
  }

  // ---- 环境编辑 ----
  const patchSsh = (i: number, patch: Partial<SshItem>) => {
    const next = sshs.map((x, j) => (j === i ? { ...x, ...patch } : x))
    setSshs(next); markDirty('hosts')
  }
  const patchDb = (i: number, patch: Partial<SshDb>) => {
    const cur = sshs[i]
    if (!cur) return
    patchSsh(i, { db: cur.db ? { ...cur.db, ...patch } : { ...blankDb(), ...patch } })
  }
  const patchAcct = (i: number, j: number, patch: Partial<{ account: string; password: string }>) => {
    const cur = sshs[i]
    if (!cur?.db) return
    patchDb(i, { accounts: cur.db.accounts.map((a, k) => (k === j ? { ...a, ...patch } : a)) })
  }
  const delAcct = (i: number, j: number) => {
    const cur = sshs[i]
    if (!cur?.db) return
    patchDb(i, { accounts: cur.db.accounts.filter((_, k) => k !== j) })
  }
  const pushAcct = () => {
    const cur = sshs[selSsh]
    if (!cur?.db) return
    const account = addAcct.account.trim()
    // 账号与密码都必须填。**不再**"留空则口令同账号" —— 那会把"漏填密码"和
    // "口令恰好与账号相同"变成同一个动作,后者是极少数场景,而前者是漏填。
    // 按钮那边已经 disabled,这里是第二道(回车键也走这条路)。
    const password = addAcct.password.trim()
    if (!account || !password) return
    patchDb(selSsh, { accounts: [...cur.db.accounts, { account, password }] })
    setAddAcct({ account: '', password: '' })
  }
  // syncEnts 是「ENT」页签唯一的写入口：连库读 gzou_t → 写回 config.json。
  // 不允许手填：清单是“从库里抄下来的”，不是人凭记忆写的。
  const syncEnts = async () => {
    const s0 = sshs[selSsh]
    if (!s0?.host) { toast.error('先填 SSH 主机'); return }
    if (!(await flushHosts())) {
      toast.error('环境还没保存成功', { description: '同步会重读配置；先把上面的错误处理掉再试' })
      return
    }
    // flush 可能把服务器补全后的环境名写回 formsRef，用最新那份点名。
    const saved = formsRef.current.sshs[selSsh] || s0
    const name = sshName(saved)
    setEntsBusy(true)
    try {
      const r = await api.entsSync(name)
      await new Promise<void>((resolve) => { loadSettings(); setTimeout(resolve, 300) })
      const extra = r.addedAccounts?.length
        ? `；新增账号 ${r.addedAccounts.join('、')}（口令请到「数据库」页签核对）`
        : ''
      toast.success(`已同步 ${r.count} 个企业${extra}`)
    } catch (e: any) {
      toast.error('同步 ENT 失败', { description: e?.message || String(e), duration: 0 })
    } finally {
      setEntsBusy(false)
    }
  }

  const addSsh = () => { setSelSsh(sshs.length); setSshs([...sshs, blankSsh()]); markDirty('hosts') }

  /**
   * 发现环境:扫描本机的 T100 设计器站点清单,让用户勾选导入。
   *
   * 为什么走这条路:TT 的环境配置在设计上就是**模仿设计器的站台管理**做的 ——
   * 主机/端口/账号/口令/登录区域/工作区这些字段两边同义,而初次装 TT 的机器上
   * 大概率已经装了设计器且存过站点。所以与其让用户对着设计器逐字段手抄,不如直接读。
   *
   * 只读:解的是设计器那份加密文件,我们**不写回**它(见 internal/designer 的包注释)。
   */
  const [disc, setDisc] = useState<{
    open: boolean
    loading: boolean
    reason: string
    sitesFile: string
    envs: DiscoveredEnv[]
    picked: Record<string, boolean>
  }>({ open: false, loading: false, reason: '', sitesFile: '', envs: [], picked: {} })

  // 候选行的稳定键:uid 优先(设计器保证唯一),没有就退回名字+下标 —— 同名站点也可能存在。
  const discKey = (e: DiscoveredEnv, i: number) => e.uid || `${e.name}#${i}`

  // 「从 JSON 导入」的上传候选:文件由浏览器选择或拖入,后端只解析上传内容,
  // 不再读取本机目录。一个全部导出文件里可能有多条站点,勾选键用后端给的 ID。
  const [imp, setImp] = useState<{
    loading: boolean
    error: string
    sites: SiteImportItem[]
    picked: Record<string, boolean>
    dragging: boolean
  }>({ loading: false, error: '', sites: [], picked: {}, dragging: false })
  const jsonInputRef = useRef<HTMLInputElement>(null)
  const importSeqRef = useRef(0)
  const jsonDragDepthRef = useRef(0)
  // 导入弹窗里的手风琴:拖入 JSON 时自动展开 JSON 分区(它可能被用户手动收起)。
  const [importSections, setImportSections] = useState<string[]>(['designer', 'json'])
  // 导出落点:记住上一次选的目录,同一个目录反复导出多份站点时省一步。
  const [exportDir, setExportDir] = useState('')

  // 读设计器清单(弹窗里那个「重新扫描」也走它)。
  const loadDiscover = () => {
    setDisc((d) => ({ ...d, loading: true, reason: '' }))
    api.discoverEnvs().then((r) => {
      // 默认**一条都不勾**:导入哪几条是用户的决定,替人预勾等于替人做主 ——
      // 已存在的名字只在行上标「已存在」,勾不勾由用户点。
      const picked: Record<string, boolean> = {}
      ;(r.envs || []).forEach((e, i) => {
        picked[discKey(e, i)] = false
      })
      setDisc((d) => ({ ...d, loading: false, reason: r.reason || '', sitesFile: r.sitesFile || '', envs: r.envs || [], picked }))
    }).catch((e: any) => {
      setDisc((d) => ({ ...d, loading: false, reason: e?.message || String(e) }))
    })
  }

  // 上传 JSON 文件并解析成候选。多份文件、以及一个「全部导出」文件里的多个站点
  // 都走这一条路;默认一条都不勾,重名的只在行上标「已存在」。
  const loadSites = async (files: File[]) => {
    if (files.length === 0) return
    const seq = ++importSeqRef.current
    setImp((s) => ({ ...s, loading: true, error: '', sites: [], picked: {} }))
    try {
      const r = await api.importSites(files)
      if (seq !== importSeqRef.current) return
      const picked: Record<string, boolean> = {}
      ;(r.sites || []).forEach((it) => {
        if (it.site) picked[it.id] = false
      })
      setImp((s) => ({ ...s, loading: false, sites: r.sites || [], picked }))
    } catch (ex: any) {
      if (seq !== importSeqRef.current) return
      setImp((s) => ({ ...s, loading: false, error: ex?.message || String(ex) }))
    }
  }

  // 打开导入弹窗:设计器清单每次现扫(它读的是本机文件,很便宜);
  // JSON 候选清空,等用户当场选文件或拖进来。
  const openImport = () => {
    importSeqRef.current++
    jsonDragDepthRef.current = 0
    setImp({ loading: false, error: '', sites: [], picked: {}, dragging: false })
    setImportSections(['designer', 'json'])
    setDisc({ open: true, loading: true, reason: '', sitesFile: '', envs: [], picked: {} })
    loadDiscover()
  }

  const onJsonFileChange = (e: ChangeEvent<HTMLInputElement>) => {
    const files = Array.from(e.target.files || [])
    e.target.value = '' // 同一个文件再选一次也要触发 change
    if (files.length) void loadSites(files)
  }

  // 拖拽用深度计数:文件移过 dropzone 里的图标/文字会连续触发 enter/leave,
  // 只在真正离开整个区域时撤掉高亮。
  const hasDraggedFiles = (e: DragEvent<HTMLElement>) =>
    Array.from(e.dataTransfer.types || []).includes('Files')
  const onJsonDragEnter = (e: DragEvent<HTMLDivElement>) => {
    if (!hasDraggedFiles(e)) return
    e.preventDefault()
    jsonDragDepthRef.current += 1
    setImportSections((v) => (v.includes('json') ? v : [...v, 'json']))
    setImp((s) => (s.dragging ? s : { ...s, dragging: true }))
  }
  const onJsonDragOver = (e: DragEvent<HTMLDivElement>) => {
    if (!hasDraggedFiles(e)) return
    e.preventDefault()
    e.dataTransfer.dropEffect = 'copy'
  }
  const onJsonDragLeave = (e: DragEvent<HTMLDivElement>) => {
    if (!hasDraggedFiles(e)) return
    jsonDragDepthRef.current = Math.max(0, jsonDragDepthRef.current - 1)
    if (jsonDragDepthRef.current === 0) setImp((s) => ({ ...s, dragging: false }))
  }
  const onJsonDrop = (e: DragEvent<HTMLDivElement>) => {
    e.preventDefault()
    jsonDragDepthRef.current = 0
    setImportSections((v) => (v.includes('json') ? v : [...v, 'json']))
    setImp((s) => ({ ...s, dragging: false }))
    const files = Array.from(e.dataTransfer.files || [])
    if (files.length) void loadSites(files)
  }

  // 两个分区勾中的一起导入。设计器那份没有数据库配置(见下),JSON 那份有就带上。
  const confirmImport = () => {
    const add: SshItem[] = []
    disc.envs.forEach((e, i) => {
      if (e.skipped || !disc.picked[discKey(e, i)]) return
      // 复用设置页的表单形状(SshItem),而不是直接塞 config.NamedSsh ——
      // 这样导入进来的环境和手填的走**同一条**保存路径(hostsPatchOf),不会有两套转换。
      add.push({
        ...blankSsh(),
        name: e.name,
        host: e.host,
        port: e.port || 22,
        user: e.user,
        password: e.password,
        zone: e.zone || '',
        workspace: e.workspace || '',
        // db 保持 blankSsh 的默认(空库):设计器的站点清单里没有数据库配置,
        // 用户导入后要在「数据库」页签自己补 —— 弹窗里也写明了这一点。
      })
    })
    imp.sites.forEach((it) => {
      if (!it.site || !imp.picked[it.id]) return
      add.push(sshItemOf(it.site))
    })

    setDisc((d) => ({ ...d, open: false }))
    if (add.length === 0) return

    // 重名:配置层不允许同名环境(validateHosts 直接拒),所以在这里给后来者加序号 ——
    // 否则用户导入完、等自动保存时才看到一句"环境名重复",还得回头自己找是谁撞了。
    const used = new Set(sshs.map((x) => sshName(x)))
    for (const it of add) {
      const base = (it.name || sshName(it)).trim()
      let name = base
      for (let n = 2; used.has(name); n++) name = `${base}-${n}`
      it.name = name
      used.add(name)
    }
    setSelSsh(sshs.length) // 选中第一条新导入的,让用户直接接着填数据库
    setSshs([...sshs, ...add])
    markDirty('hosts')
  }

  // 「导入选中」按钮上的数字:两个分区勾中的合计。
  const importPickedCount = () =>
    disc.envs.filter((e, i) => !e.skipped && disc.picked[discKey(e, i)]).length +
    imp.sites.filter((s) => s.site && imp.picked[s.id]).length

  // 导出当前站点:选目录 → 服务端按**磁盘上的配置**写 <站点名>.json。
  // 还在自动保存窗口里就置灰(按钮 side),否则导出的会是上一版配置。
  const exportSite = async () => {
    const s = sshs[selSsh]
    const name = s ? sshName(s) : ''
    if (!name) { toast.error('先在左边的「环境清单」里选一个环境'); return }
    const dir = await chooseDir(exportDir, `选择「${name}」导出到哪个目录`)
    if (!dir) return
    setExportDir(dir)
    setBusy('export')
    try {
      const r = await api.exportSite({ name, dir })
      toast.success(`已导出环境「${name}」`, { description: r.path })
    } catch (ex: any) {
      toast.error('导出失败', { description: ex?.message || String(ex) })
    } finally {
      setBusy('')
    }
  }

  // 导出全部站点:仍由用户选目录,服务端把完整清单写成一个 tt-sites.json。
  // 它和单个导出文件走同一个上传导入入口,转移多套环境时不用逐个点导出。
  const exportAllSites = async () => {
    if (sshs.length === 0) { toast.error('没有可导出的环境'); return }
    const dir = await chooseDir(exportDir, '选择全部站点导出到哪个目录')
    if (!dir) return
    setExportDir(dir)
    setBusy('export-all')
    try {
      const r = await api.exportAllSites({ dir })
      toast.success(`已导出全部 ${r.count} 个环境`, { description: r.path })
    } catch (ex: any) {
      toast.error('导出全部失败', { description: ex?.message || String(ex) })
    } finally {
      setBusy('')
    }
  }

  /**
   * 复制当前环境。
   *
   * 用途是"同一套库、换一台服务器":SSH 四元组与库连接整份抄过来,改个地址就能用,
   * 比从空白重敲一遍省事。所以这里抄的是**当前正在编辑的那份 state**(含还没保存的改动),
   * 不是 config.json 里的旧值 —— 否则"改完→复制"会把刚改的丢掉。
   *
   * 名称必须当场定下来:后端按名字认环境、重名直接 400。而截断显示名是按
   * `主机-区域` 兜底算的,空名字的两条会撞成同一个键 —— 所以这里始终写一个显式名字
   * (原名/显示名 + -copy,撞了就再往后取 -copy2、-copy3)。
   *
   * 刻意**不**顺手做别的动作:复制多半是为了试一套新参数,顺手把线上某个环境改掉
   * 的代价比多点一下大得多。两个动作分开。
   */
  const dupSsh = (i: number) => {
    const src = sshs[i]
    if (!src) return
    const base = (src.name || sshName(src) || '环境') + '-copy'
    const taken = new Set(sshs.map((x) => sshName(x)))
    let name = base
    for (let n = 2; taken.has(name); n++) name = `${base}${n}`
    // 深拷贝:db 与 accounts 都是嵌套对象,浅拷贝会让两个环境共用同一个账号数组,
    // 改一处两处都变(而且 dirty 标记只认 hosts 节,这种串改极难排查)
    const item: SshItem = {
      ...src, name,
      db: src.db ? { ...src.db, accounts: src.db.accounts.map((a) => ({ ...a })) } : null,
    }
    setSshs([...sshs, item])
    setSelSsh(sshs.length)
    markDirty('hosts')
  }
  // setDefaultEnv 已删除:"设为默认环境"这个动作本身没有了
  // (默认环境已移除,环境一律由 --env / 会话面板点名)。
  // 删除环境:先弹窗二次确认(误删代价高且不可撤销),确定后立即落盘保存
  const askDelSsh = () => { if (sshs[selSsh]) setDelTarget(selSsh) }
  const confirmDelSsh = async () => {
    const i = delTarget
    setDelTarget(null)
    if (i === null || !sshs[i]) return
    const next = sshs.filter((_, j) => j !== i)
    setSelSsh(Math.max(0, Math.min(i, next.length - 1)))
    setSshs(next)
    formsRef.current = { ...formsRef.current, sshs: next }
    markDirty('hosts')
    await enqueueSave(['hosts'], next) // 确认删除 = 立即落盘（自动保存不会等 500ms）
  }

  // ---- 数据库页操作(针对当前环境的 db) ----
  // 从服务器获取:登录当前环境的 SSH 自动探测连接要素回填(辅助)
  const fetchFromServer = async () => {
    const s = sshs[selSsh]
    const d = s?.db
    if (!s?.host || !s?.user) { toast.error('请先填写 SSH 主机与账号'); return }
    if (!d) return
    setBusy('fetch')
    try {
      const r = await api.probeDB({ host: s.host, port: s.port || 22, user: s.user, password: s.password, zone: s.zone, type: d.type || 'oracle' })
      const patch: Partial<SshDb> = {}
      // 主机地址:服务器解析出的是 IP 就直接用;是服务器内部主机名(客户端多半不可达)则回填 SSH 主机
      // —— T100 的库通常与应用服务器同机,SSH 能连上就意味着该地址客户端可达。
      const probedHost = (r.host || '').trim()
      const isIP = /^\d{1,3}(\.\d{1,3}){3}$/.test(probedHost)
      const hostVal = (isIP ? probedHost : '') || (s.host || '').trim()
      if (hostVal) patch.host = hostVal
      if (r.type === 'kingbase') {
        if (r.database) patch.database = r.database
        if (r.port) patch.port = r.port
        // 结果的三种语气分开报:note 是"获取到了但有话要说"(信息),没有 note 才是干净成功。
        if (r.note) toast.info('获取完成,但有一处要确认', { description: r.note })
        else toast.success(`已获取金仓库信息:${r.database || '?'} @ ${hostVal || '?'}:${r.port || '?'}`, {
          description: '主机地址按 SSH 主机回填;如需从别处连库请手工调整。',
        })
      } else {
        if (r.service || r.tns) patch.service = r.service || r.tns || ''
        if (r.port) patch.port = r.port
        const inner = probedHost && !isIP ? `(服务器内部名 ${probedHost} 客户端多半不可达,已改用 SSH 主机)` : ''
        const detail = `服务器解析地址 ${probedHost || '未知'}:${r.port || '?'}(service ${r.service || r.tns || '?'});主机地址已回填 ${hostVal || '?'}${inner}`
        if (r.note) toast.error('获取到的信息需要确认', { description: r.note + ';' + detail })
        else toast.success('已从服务器获取库连接要素', { description: detail })
      }
      if (Object.keys(patch).length) patchDb(selSsh, patch)
    } catch (ex: any) {
      toast.error('从服务器获取失败', { description: ex?.message || String(ex) })
    } finally { setBusy('') }
  }
  // 附加账号行验证:服务器侧以 账号+密码 连当前环境的显式目标库
  const verifyAcct = async (j: number) => {
    const i = selSsh
    const s = sshs[i]
    const d = s?.db
    const row = d?.accounts?.[j]
    if (!s?.host || !s?.user) { toast.error('请先填写 SSH 主机与账号'); return }
    if (!d?.host.trim()) { toast.error('请先填写数据库主机地址'); return }
    if (!row?.account.trim()) { toast.error('账号不能为空'); return }
    setAccProbe({ i: j, state: 'testing' })
    try {
      await api.dbAccVerify({
        host: s.host, port: s.port || 22, user: s.user, password: s.password, zone: s.zone,
        type: d.type || 'oracle', account: row.account.trim(), acctPassword: row.password,
        dbHost: d.host.trim(), dbPort: d.port || 0,
        ...(d.type === 'kingbase' ? { dbDatabase: d.database.trim() } : { dbSvc: d.service.trim() }),
      })
      // 行内只留状态(图标/禁用),文案走 toast —— 那行字原来内联在账号表格下面,
      // 出现与消失都会顶动下面所有内容。
      setAccProbe({ i: j, state: 'ok' })
      toast.success(`账号 ${row.account.trim()} 连接正常`)
    } catch (ex: any) {
      setAccProbe({ i: j, state: 'err' })
      toast.error(`账号 ${row.account.trim()} 验证失败`, { description: ex?.message || String(ex) })
    }
  }
  // 客户端直连测试:验证「本机 → 库」这条链路真的通(与服务器侧验证互补)。
  // viaSsh 不在表单里(手工写在 config.json),但**必须带上**:真实查询走的就是这条隧道,
  // 不带就等于测另一条根本不存在的直连线路(表现为一直超时,而查询其实是好的)。
  const testConn = async () => {
    const d = sshs[selSsh]?.db
    if (!d?.host.trim()) { toast.error('请先填写数据库主机地址'); return }
    setBusy('conn')
    try {
      const r = await api.connTest({
        type: d.type || 'oracle', host: d.host.trim(), port: d.port || 0,
        service: d.service.trim(), database: d.database.trim(),
        accounts: d.accounts.map((a) => ({ account: a.account.trim(), password: a.password })).filter((a) => a.account),
        viaSsh: d.viaSsh,
      })
      const ver = (r.serverVersion || '').split('\n')[0]
      const how = r.via === 'tunnel' ? '(经 SSH 隧道)' : ''
      if (r.ok) toast.success(`连接正常${how}:${ver}`)
      else toast.error(r.stage === 'version' ? '取版本失败' : '连接失败', { description: r.error })
    } catch (ex: any) {
      toast.error('连接失败', { description: ex?.message || String(ex) })
    } finally { setBusy('') }
  }

  // SSH 链路自检:用**表单里的当前值**真登一次(可以不先保存)。
  // 与「从服务器获取」分工:那一步登进去探库要素并回填;这里只回答"能不能登进去",
  // 用主机名回话 —— 跳板/端口转发环境下,只说 ok 看不出连到的到底是哪台。
  const testSSH = async () => {
    const s = sshs[selSsh]
    if (!s?.host.trim() || !s?.user.trim()) { toast.error('请先填写 IP 主机与账号'); return }
    setBusy('ssh')
    try {
      const r = await api.sshTest({ host: s.host.trim(), port: s.port || 22, user: s.user.trim(), password: s.password })
      const detail = [r.hostname, r.note].filter(Boolean).join(';')
      toast.success(`SSH 连接正常:${r.address}`, { description: detail || undefined })
    } catch (ex: any) {
      toast.error('SSH 连接失败', { description: ex?.message || String(ex) })
    } finally { setBusy('') }
  }

  // ---- 命令行集成(用户 PATH) ----
  const doInstall = async (add: boolean) => {
    setInstallBusy(true)
    try {
      const st = add ? await api.installAdd() : await api.installRemove()
      setStatus((prev) => (prev ? { ...prev, install: st } : prev))
      // 成功要提醒的是"下一步动作"(新开终端才生效)——一句话,放 toast 里正合适。
      toast.success(add
        ? `已把 ${st.exeDir} 加入用户 PATH`
        : `已从用户 PATH 移除 ${st.exeDir}`, {
        description: add ? '新开的终端即可直接敲 tt。' : undefined,
      })
    } catch (ex: any) {
      toast.error('修改用户 PATH 失败', { description: ex?.message || String(ex) })
    } finally { setInstallBusy(false) }
  }

  // ---- tt 自身的更新 ----
  // 查:人去点才联网(服务不轮询——见 internal/web/update.go 的三条纪律)。
  const doUpdateCheck = async () => {
    setUpdBusy('check')
    try {
      const r = await api.updateCheck()
      if (!r.ok) {
        toast.error(r.error || '检查未成', { description: r.where })
        return
      }
      setUpd((prev) => (prev ? { ...prev, check: r.check, hint: r.hint } : prev))
      // 有新版是"信息"(用户可能不急),已是最新是"成功" —— 语气不同,但都不该顶动卡片。
      if (r.check?.newer) toast.info(r.hint || `有新版本 ${r.check?.latest}`)
      else toast.success(`已是最新(${r.check?.latest})`)
    } catch (ex: any) {
      toast.error('检查更新失败', { description: ex?.message || String(ex) })
    } finally { setUpdBusy('') }
  }

  // 装:服务端拉一个 `tt update --yes` 子进程去做 —— 本服务几分钟后会被它停掉替换,
  // 所以这里只能告诉用户“已接手”,不能等结果。
  // 这条确认尤其不能省:它会把当前服务停掉,页面随后断开。
  const doUpdateApply = () => {
    setAsk({
      title: '要现在升级 tt 吗?',
      desc: '下载并校验完成后会停掉本服务并替换程序文件,\n本页随后会断开,请稍后重新打开。',
      confirmText: '开始升级',
      run: () => void applyUpdate(),
    })
  }
  const applyUpdate = async () => {
    setUpdBusy('apply')
    try {
      const r = await api.updateApply()
      // 用 duration:0 —— 这条之后本服务会被更新器停掉、页面随即断开,
      // 信息必须留在屏幕上让用户看到(默认 8 秒可能还没读完页面就断了)。
      toast.success(r.note || `更新器已接手(pid ${r.pid})`, { duration: 0 })
    } catch (ex: any) {
      toast.error('交棒给更新器失败', { description: ex?.message || String(ex) })
    } finally { setUpdBusy('') }
  }

  // ---- 缓存清理 ----
  // 只删可再生的中间数据(后端只认 internal/config 那份清单);config.json 不碰。
  // 后端把清完的状态一起回,所以这里不必再打一次 configStatus。
  const doClearCache = async () => {
    setCacheBusy(true)
    try {
      const r = await api.cacheClear()
      setStatus((prev) => (prev ? { ...prev, cache: r.cache } : prev))
      toast.success(r.removed > 0
        ? `已清理 ${r.removed} 个文件,释放 ${fmtBytes(r.freed)}`
        : '没有可清理的文件')
    } catch (ex: any) {
      toast.error('清理缓存失败', { description: ex?.message || String(ex) })
    } finally { setCacheBusy(false) }
  }



  // ---- 源码镜像 / 字典同步(动作) ----
  // 只在「数据字典」分区且正在跑的时候轮询:本页是常驻挂载的,无脑轮询会一直打后端。
  // 环境不再需要在这里挑一个"当前项"了 —— 动作由表格里那一行给出(见 pullMirror/runSync 的参数)。
  const refreshMirror = useCallback(async () => {
    try { setMirror(await api.mirror()) } catch { /* 取不到就不显示操作区,不打扰 */ }
  }, [])
  const refreshSync = useCallback(async () => {
    try { setSync(await api.dbsync()) } catch { /* 同上 */ }
  }, [])
  useEffect(() => {
    if (section !== 'data-dict') return
    void refreshMirror(); void refreshSync()
  }, [section, refreshMirror, refreshSync])
  const mirrorRunning = !!mirror?.job?.running
  const syncRunning = !!sync?.job?.running
  useEffect(() => {
    if (!mirrorRunning) return
    const t = window.setInterval(() => { void refreshMirror() }, 800)
    return () => window.clearInterval(t)
  }, [mirrorRunning, refreshMirror])
  useEffect(() => {
    if (!syncRunning) return
    const t = window.setInterval(() => { void refreshSync() }, 800)
    return () => window.clearInterval(t)
  }, [syncRunning, refreshSync])

  // 任务结束时再取一次：轮询随 running=false 停下，不补这一下的话
  // 「本地库」列会一直停在“未同步”，直到切分区或刷新页面。
  useEffect(() => {
    if (sync?.job?.done && !sync.job.running) void refreshSync()
  }, [sync?.job?.done, sync?.job?.running, refreshSync])

  // 环境名由调用的那一行给出 —— 表格里每行一个按钮,不再有"先选环境"这一步。
  // 两种模式,确认策略不同:
  //   · 增量(默认)—— 只覆盖服务器上变过的文件,不动本地其它文件,可逆且快,直接跑;
  //   · 全量(--full)—— 整目录替换,服务器上已删的本地也会消失,先弹确认。
  // 没有本地基线时后端会自己转全量(见 internal/host/mirror.go 的 full 判定),
  // 那种情况下增量按钮也会做全量的事,所以按钮文案与确认都按"有没有基线"分流。
  const pullMirror = (env: string, full: boolean, hasBaseline: boolean) => {
    if (!env) return
    if (!full && hasBaseline) { void doMirror(env, false); return }
    setAsk({
      title: `全量拉取环境「${env}」?`,
      desc: '将在服务器上重压全部白名单文件,并整目录替换本地镜像\n(服务器上已删除的文件,本地也会消失)。耗时约几分钟。',
      confirmText: '全量拉取',
      run: () => void doMirror(env, true),
    })
  }
  // 原生目录选择器；选中后写回该环境的 mirrorDir。
  const pickMirrorDir = async (env: string, index: number, initial: string) => {
    if (index < 0) return
    const path = await chooseDir(initial, `选择环境「${env}」的镜像目录`)
    if (path) patchSsh(index, { mirrorDir: path })
  }
  const pickDictRoot = async () => {
    const path = await chooseDir(dict.dictDir.trim() || sync?.dir || '', '选择本地库根目录')
    if (!path) return
    setDict((s) => ({ ...s, dictDir: path }))
    markDirty('dict')
  }
  const pickEnvDictDir = async (env: string, index: number, initial: string) => {
    if (index < 0) return
    const path = await chooseDir(initial, `选择环境「${env}」的库目录`)
    if (path) patchSsh(index, { dictDir: path })
  }

  const doMirror = async (env: string, full: boolean) => {
    setOpBusy('mirror')
    try {
      await api.mirrorPull(env, full)
      await refreshMirror()
      // 刻意不给"已开始…"这种成功提示:进度块马上就会出现,并写着环境与进行中状态 ——
      // 同一件事在一屏里说两遍就是噪音。
      // (失败才留提示:失败原因只有它能说清,见下面的 catch。)
    } catch (ex: any) {
      toast.error('拉取源码镜像失败', { description: ex?.message || String(ex) })
    } finally { setOpBusy('') }
  }
  /**
   * 停止正在跑的拉取。不弹二次确认:这个动作本身就是"撤销误点",再让它过一道确认
   * 等于把最需要即时性的操作拖慢一步。后端的取消是**异步**的(SFTP 读到下一个分片才返回),
   * 所以这里不 await 到"真的停了"—— 立刻回读一次让轮询接管,按钮随即变成「正在停止…」。
   */
  const stopMirror = async () => {
    try {
      await api.mirrorStop()
      await refreshMirror()
    } catch (ex: any) {
      toast.error('停止失败', { description: ex?.message || String(ex) })
    }
  }
  const runSync = (env: string) => {
    if (!env) return
    setAsk({
      title: `同步环境「${env}」的字典数据?`,
      desc: `目标:${(sync?.envs.find((e) => e.name === env)?.dbPath || '')}\n将覆盖本机的字典库（旧库自动备份），需要几分钟。`,
      confirmText: '开始同步',
      run: () => void doSync(env),
    })
  }
  const doSync = async (env: string) => {
    setOpBusy('sync')
    try {
      await api.dbsyncRun(env)
      await refreshSync()
      // 成功不给提示,理由同 doMirror(进度块随后就把这件事说清了)
    } catch (ex: any) {
      toast.error('同步字典数据失败', { description: ex?.message || String(ex) })
    } finally { setOpBusy('') }
  }
  /** 停止正在跑的同步(理由同 stopMirror:不二次确认,异步取消不等待)。 */
  const stopSync = async () => {
    try {
      await api.dbsyncStop()
      await refreshSync()
    } catch (ex: any) {
      toast.error('停止失败', { description: ex?.message || String(ex) })
    }
  }

  // 「清理」：删掉该环境在本机的那份数据（镜像目录 / 本地字典库）。**不可撤销**，所以先确认；
  // 删完立刻回读，那一行的「已同步 / 已有镜像」当场变回未同步/未拉取 —— 用户自己看得见结果，
  // 不需要再弹一句"清理成功"。
  const clearMirror = (env: string, path: string) => {
    setAsk({
      title: `清理环境「${env}」的源码镜像？`,
      desc: `将删除目录：${path}\n删完可以重新拉取；删掉的内容不能恢复。`,
      confirmText: '清理',
      run: () => void doClearMirror(env),
    })
  }
  const doClearMirror = async (env: string) => {
    setOpBusy('mirror')
    try {
      await api.mirrorClear(env)
      await refreshMirror()
    } catch (ex: any) {
      toast.error('清理镜像失败', { description: ex?.message || String(ex) })
    } finally { setOpBusy('') }
  }
  const clearSync = (env: string, dbPath: string) => {
    setAsk({
      title: `清理环境「${env}」的本地字典库？`,
      desc: `将删除文件：${dbPath}\n删完可以重新同步；本地那份不能恢复。`,
      confirmText: '清理',
      run: () => void doClearSync(env),
    })
  }
  const doClearSync = async (env: string) => {
    setOpBusy('sync')
    try {
      await api.dbsyncClear(env)
      await refreshSync()
    } catch (ex: any) {
      toast.error('清理本地字典库失败', { description: ex?.message || String(ex) })
    } finally { setOpBusy('') }
  }

  // 还没读到配置：失败就给失败态 + 重试，别让人永远停在"加载配置中…"
  // （实测：挡住 /api/hosts 后这一页永久转圈，恢复网络也不会自己回来 —— 只有切走再回来才重新拉）。
  if (!cfg) {
    return (
      <div className="flex min-h-0 flex-1 flex-col items-center justify-center gap-2 p-6 text-center text-xs">
        {loadErr ? (
          <>
            <div className="text-sm text-red-600 dark:text-red-400">读取配置失败</div>
            <div className="max-w-2xl whitespace-pre-wrap text-muted-foreground">{loadErr}</div>
            <button onClick={() => loadSettings()}
              className="rounded-ui border border-border px-2 py-1 text-muted-foreground hover:bg-accent hover:text-foreground">
              重试
            </button>
          </>
        ) : (
          <div className="text-muted-foreground">加载配置中…</div>
        )}
      </div>
    )
  }
  const cur = sshs[selSsh]
  const curDb = cur?.db
  // 设计器清单里有、TT 里也有的名字 —— 用于在「发现环境」弹窗里标注"已存在"。
  const existingNames = new Set(sshs.map((x) => sshName(x)))
  // isCurDefault 已删除:没有"默认环境"可判了(见上面 setDefaultEnv 的说明)。
  // 表格里那些行级动作的共用禁用条件:别的操作在跑、或这个动作自身在跑
  const mirrorBusy = mirrorRunning || opBusy !== ''
  const syncBusy = syncRunning || opBusy !== ''
  // 渲染期现算的 anyDirty 已在上面算过（它同时给"刷新确认"那条 effect 用），这里不再重复
  // 每个环境的按钮可用性：目录来自全局根或该环境自己的覆盖，且相关设置在自动保存后再点。
  const mirrorRowReady = (name: string) => {
    const ssh = sshs.find((x) => sshName(x) === name)
    return !!(ssh?.mirrorDir.trim() || dict.mirrorDir.trim()) && !isDirty('mirror') && !isDirty('hosts')
  }


  return (
    // flex-1 + min-w-0:填满活动栏右侧的整块区域。少了它这个根会按内容宽度撑开,
    // 于是外层的滚动条落在内容列的右缘(页面中间),右边留一大片空白 —— 滚动条看着像没贴着边。
    // 填满之后里面的 mx-auto max-w-3xl 才真正居中,标题与卡片始终对齐在同一条竖线上。
    <div className="flex h-full min-h-0 min-w-0 flex-1 text-xs">
      {/* 左侧导航:四个分区各一行。
          分区不带图标,也不给「设置」这类标题 —— 这一栏本身就在设置页里,
          重复一遍栏名是废话,而图标只是把每个分区名往右推了一格。
          原先选中项下面还会展开该分区的卡片清单,已经去掉:右边一屏就是那个分区的全部卡片,
          清单只是把它们再念一遍。
          p-1 是给选中项的 rounded-ui 留出边距:栏内不留白的话,圆角会被这一栏的
          overflow-auto 直接裁掉,选中项看着还是直角。 */}
      <div className="flex w-44 shrink-0 flex-col gap-0.5 overflow-auto border-r border-border p-1">
        {SETTINGS_SECTIONS.map((s) => {
          const active = section === s.key
          return (
            <button
              key={s.key}
              onClick={() => setSection(s.key)}
              className={cn('flex w-full items-center rounded-ui px-2 py-1.5 text-left transition-colors',
                active ? 'bg-accent font-medium text-accent-foreground' : 'text-muted-foreground hover:bg-accent/60 hover:text-foreground')}
            >
              <span className="min-w-0 flex-1 truncate">{s.label}</span>
            </button>
          )
        })}
      </div>

      {/* 右侧内容区:当前分区的全部卡片,整体滚动。
          站点管理是左右两栏(左边环境清单、右边连接表单),列宽放宽一档给表单留出原来的舒适宽度;
          技能的分发是五列矩阵,同样放宽一档;其余分区都是单列设置列表,仍然收在 max-w-3xl。
          px-1 不是给排版留白,是给**输入框的聚焦环**留位置:内层 mx-auto 的宽度就等于卡片宽度,
          卡片里贴边的输入框 focus 时 ring 要往外扩约 2px,没有这点余量就会被本层的
          overflow-auto 裁掉 —— 表现是"选中时高亮缺一条边/一角"。 */}
      <div className={cn('min-h-0 flex-1 px-1', section === 'sites' ? 'overflow-hidden' : 'overflow-auto')}>
        <div className={cn('mx-auto p-4', section === 'sites'
          ? 'flex h-full min-h-0 max-w-5xl flex-col gap-3'
          : section === 'skills' || section === 'plugins' ? 'max-w-5xl space-y-3' : 'max-w-3xl space-y-3')}>
          <div className="flex items-center justify-between gap-2">
            <h2 className="text-sm font-medium text-foreground">
              {SETTINGS_SECTIONS.find((s) => s.key === section)?.label}
            </h2>
          </div>

          {/* ============ 站点管理(左右两栏:环境清单 | 连接表单) ============ */}
          {section === 'sites' && (
            <div className="grid min-h-0 flex-1 grid-cols-[16rem_1fr] gap-3">
              {/* 两栏一起填满弹窗余下的高度:环境再多也不顶高页面,列表/表单各自在卡片里滚。
                  不再定死 40rem —— 那会让小窗口出现外层滚动、把页签行和底部按钮推出视野。 */}
              <Card
                id="card-sites-list"
                panel
                title="环境清单"
              >
                {/* 列表撑满卡片余下的高度、自己滚:环境再多也不顶高卡片,
                    「新增环境」钉在卡片底部,不用翻到列表末尾去找 */}
                <div className="min-h-0 flex-1 space-y-0.5 overflow-auto">
                  {sshs.length === 0 && <div className="py-2 text-muted-foreground">(空)</div>}
                  {sshs.map((e, i) => {
                    return (
                      <div key={i}
                        className={cn('flex items-center gap-1 rounded-ui px-1.5 py-1 transition-colors',
                          i === selSsh ? 'bg-accent text-accent-foreground' : 'hover:bg-accent/50')}>
                        <button className="min-w-0 flex-1 text-left" onClick={() => setSelSsh(i)}>
                          <span className="block truncate">{sshName(e) || '(新环境)'}</span>
                          <span className="block truncate text-[11px] text-muted-foreground">
                            {e.zone || '-'} · {e.port || '-'} · {e.db ? (e.db.type === 'kingbase' ? '金仓' : 'Oracle') : '无库'}
                          </span>
                        </button>
                        {/* 默认环境标记与「设为默认」按钮都已移除:没有"默认环境"这个概念了,
                            环境一律由 --env / 会话面板点名(见 config.Hosts 的注释)。 */}
                      </div>
                    )
                  })}
                </div>
                <div className="flex items-center gap-2">
                  <Button variant="outline" size="sm" onClick={addSsh}><Plus className="h-3.5 w-3.5" />新增环境</Button>
                  {/* 导入 = 两个来源(本机设计器的站点清单 / TT 导出的 JSON),都在一个弹窗里,
                      用 Accordion 分两区。设计器那条的由来:TT 的环境字段就是照设计器做的,
                      初次装 TT 的机器上大概率已经存过站点,省掉逐字段手抄。 */}
                  <Button variant="ghost" size="sm" onClick={openImport}
                    title="从本机设计器的站点清单，或 TT 导出的 JSON 导入环境">
                    <SquareArrowRightEnter className="h-3.5 w-3.5" />导入环境
                  </Button>
                </div>
              </Card>

              <Card id="card-sites-conn" panel>
                {!cur ? (
                  <div className="py-2 text-muted-foreground">先在左边的「环境清单」里选一个环境,或新增一个。</div>
                ) : (
                  <>
                    {/* 一行放完:页签在左、复制/删除在右。这一行固定在卡片顶部，
                        滚动的是下面的 TabsContent —— 按钮不会被表单内容顶出去。 */}
                    <Tabs value={envTab} onValueChange={(v) => setEnvTab(v as 'ssh' | 'db' | 'ents')} className="flex min-h-0 flex-1 flex-col">
                      <div className="flex items-center gap-2">
                        <TabsList>
                          <TabsTrigger value="ssh">SSH 服务器</TabsTrigger>
                          <TabsTrigger value="db">数据库</TabsTrigger>
                          <TabsTrigger value="ents">ENT</TabsTrigger>
                        </TabsList>
                        <span className="ml-auto flex items-center gap-2">
                          <Button variant="ghost" size="sm"
                            disabled={busy !== '' || pickingDir || isDirty('hosts')}
                            title={isDirty('hosts')
                              ? '改动正在自动保存，稍等再导出'
                              : '导出当前环境为 JSON（含口令，注意存放）'}
                            onClick={() => void exportSite()}>
                            <SquareArrowOutUpRight className={cn('h-3.5 w-3.5', busy === 'export' && 'animate-pulse')} />导出
                          </Button>
                          <Button variant="ghost" size="sm"
                            disabled={busy !== '' || pickingDir || isDirty('hosts') || sshs.length === 0}
                            title={isDirty('hosts')
                              ? '改动正在自动保存，稍等再导出'
                              : '导出全部环境为一个 JSON 文件（含口令，注意存放）'}
                            onClick={() => void exportAllSites()}>
                            <SquareArrowOutUpRight className={cn('h-3.5 w-3.5', busy === 'export-all' && 'animate-pulse')} />导出全部
                          </Button>
                          <Button variant="ghost" size="sm" title="复制该环境(SSH 与数据库连接整份抄一份,名称自动加 -copy)"
                            onClick={() => dupSsh(selSsh)}>
                            <Copy className="h-3.5 w-3.5" />复制
                          </Button>
                          <Button variant="ghost" size="sm" title="删除该环境" onClick={askDelSsh}>
                            <Trash2 className="h-3.5 w-3.5" />删除
                          </Button>
                        </span>
                      </div>

                      <TabsContent value="ssh" forceMount className="mt-3 flex min-h-0 flex-1 flex-col space-y-3 overflow-auto data-[state=inactive]:hidden">
                        <div className="grid grid-cols-2 gap-x-4 gap-y-3">
                          <Field label="环境名称" required>
                            <Input className={input} value={cur.name} placeholder="如 正式区"
                              onChange={(e) => patchSsh(selSsh, { name: e.target.value })} />
                          </Field>
                          <Field label="IP 主机" required>
                            <Input className={input} value={cur.host} onChange={(e) => patchSsh(selSsh, { host: e.target.value })} />
                          </Field>
                          <Field label="端口" required>
                            {/* min/max 让浏览器先挡一道最明显的手误；真正的权威仍是服务端的 validateHosts */}
                            <Input className={input} type="number" min={1} max={65535} value={cur.port || ''}
                              onChange={(e) => patchSsh(selSsh, { port: Number(e.target.value) || 22 })} />
                          </Field>
                          <Field label="登录区域" required>
                            <Input className={input} value={cur.zone} placeholder="31开发/35测试/36正式/39PATCH/t出货"
                              onChange={(e) => patchSsh(selSsh, { zone: e.target.value })} />
                          </Field>
                          <Field label="账号" required>
                            <Input className={input} value={cur.user} onChange={(e) => patchSsh(selSsh, { user: e.target.value })} />
                          </Field>
                          <Field label="密码" required>
                            <div className="relative">
                              <Input className={input} type={showPwd ? 'text' : 'password'} value={cur.password}
                                onChange={(e) => patchSsh(selSsh, { password: e.target.value })} />
                              <button type="button" title={showPwd ? '隐藏密码' : '显示密码'}
                                onClick={() => setShowPwd((v) => !v)}
                                className="absolute top-1/2 right-1 -translate-y-1/2 p-0.5 text-muted-foreground hover:text-foreground">
                                {showPwd ? <EyeOff className="h-3.5 w-3.5" /> : <Eye className="h-3.5 w-3.5" />}
                              </button>
                            </div>
                          </Field>
                          {/* 工作区目录:它决定"这套源码在哪、包往哪出",是跑 tt dev tzs 的
                              **前置条件**(留空运行类动词直接拒启),所以是这一页最需要确认的一项。
                              从前后面还跟着一个 TOPENT 输入框 —— 企业编号已从环境配置整体移除
                              (不再有"环境默认企业"),ENT 改成开会话时每次显式给。 */}
                          <Field label="工作区目录" className="col-span-2">
                            <Input className={input} value={cur.workspace} placeholder="D:\\t100_wrok_dir\\客户\\prd"
                              onChange={(e) => patchSsh(selSsh, { workspace: e.target.value })} />
                          </Field>
                        </div>
                        {/* SSH 链路自检:留在表单流里、不塞进上面那行页签操作 ——
                            「复制/删除」是环境的动作,这里是"这一组连接参数现在通不通"。
                            与数据库页签的「测试连接」同一手法:结果只走 toast,不顶动布局。 */}
                        <div className="flex items-center gap-2">
                          <Button variant="outline" size="sm"
                            disabled={busy !== '' || !cur.host.trim() || !cur.user.trim()}
                            title={!cur.host.trim() || !cur.user.trim()
                              ? '先填 IP 主机与账号'
                              : '用当前填写的信息登录一次，看看能不能连通（不必先保存）'}
                            onClick={() => void testSSH()}>
                            <Zap className={cn('h-3.5 w-3.5', busy === 'ssh' && 'animate-spin')} />测试连接
                          </Button>
                        </div>
                      </TabsContent>

                      <TabsContent value="db" forceMount className="mt-3 flex min-h-0 flex-1 flex-col space-y-3 overflow-auto data-[state=inactive]:hidden">
                        {curDb == null ? (
                          <div className="border border-dashed border-border p-4 text-center text-muted-foreground">
                            <p className="mb-2">该环境尚未挂载数据库连接</p>
                          <Button variant="outline" size="sm" onClick={() => patchDb(selSsh, {})}>添加数据库</Button>
                        </div>
                      ) : (
                        <>
                          <div className="grid grid-cols-2 gap-x-4 gap-y-3">
                            <Field label="类型" required>
                              <Select value={curDb.type || 'oracle'} onValueChange={(v) => patchDb(selSsh, { type: v })}>
                                <SelectTrigger className="h-7 w-full text-xs"><SelectValue /></SelectTrigger>
                                <SelectContent>
                                  <SelectItem value="oracle">Oracle</SelectItem>
                                  <SelectItem value="kingbase">金仓(KingbaseES)</SelectItem>
                                </SelectContent>
                              </Select>
                            </Field>
                            <Field label="主机地址" required>
                              <Input className={input} value={curDb.host} placeholder="客户端与服务器侧均可达"
                                onChange={(e) => patchDb(selSsh, { host: e.target.value })} />
                            </Field>
                            <Field label="端口" required>
                              <Input className={input} type="number" min={0} max={65535} value={curDb.port || ''}
                                placeholder={curDb.type === 'kingbase' ? '54321' : '1521'}
                                onChange={(e) => patchDb(selSsh, { port: Number(e.target.value) || 0 })} />
                            </Field>
                            {curDb.type === 'kingbase' ? (
                              <Field label="库名" required>
                                <Input className={input} value={curDb.database} placeholder="如 topprd"
                                  onChange={(e) => patchDb(selSsh, { database: e.target.value })} />
                              </Field>
                            ) : (
                              <Field label="服务名(SERVICE_NAME)" required>
                                <Input className={input} value={curDb.service} placeholder="如 t35prd"
                                  onChange={(e) => patchDb(selSsh, { service: e.target.value })} />
                              </Field>
                            )}
                          </div>
                          <label className="mt-3 flex items-center gap-2 text-[11px] text-muted-foreground">
                            <input type="checkbox" checked={curDb.readonlySql !== false}
                              onChange={(e) => patchDb(selSsh, { readonlySql: e.target.checked ? undefined : false })} />
                            允许 AI 执行只读 SQL（默认开启；关掉后 AI 查不了库）
                          </label>
                          <div className="mt-3 flex items-center gap-2">
                            <Button variant="outline" size="sm" disabled={busy !== '' || !cur.host || !cur.user}
                              title={!cur.host || !cur.user ? '先填 SSH 主机与账号' : '登录服务器，读出库地址等信息并回填'}
                              onClick={() => void fetchFromServer()}>
                              <RefreshCw className={cn('h-3.5 w-3.5', busy === 'fetch' && 'animate-spin')} />从服务器获取
                            </Button>
                            <Button variant="outline" size="sm" disabled={busy !== '' || !curDb.host.trim()}
                              title="从本机直连该库,验证网络与账号"
                              onClick={() => void testConn()}>
                              <Zap className={cn('h-3.5 w-3.5', busy === 'conn' && 'animate-spin')} />测试连接
                            </Button>
                          </div>
                          {/* 这里原先是一块「从服务器获取 / 测试连接」的结果条(左边一道彩条 +
                              带底色的段落)。它一出现就把下面的账号列表整块往下推 ——
                              而那正是用户最常看的一张表。现在结果走统一 toast。 */}

                          <div className="mt-4">
                            <div className="mb-1 text-[11px] text-muted-foreground">
                              账号列表
                            </div>
                            {/* 账号可能很多:表格封顶 16rem 后就地滚,表头 sticky 常驻。
                                滚动容器由我们自己提供(container={false}) —— 用 Table 自带的
                                那个 overflow-x-auto 包一层的话,它就成了滚动祖先,th 的 sticky 会失效。
                                表头底色必须不透明(默认 bg-muted/50 是半透明的),否则行会从表头透出来。 */}
                            <div className={cn(TABLE_FRAME, 'max-h-64 overflow-auto')}>
                              <Table container={false}>
                                <TableHeader>
                                  <TableRow className="hover:bg-transparent">
                                    <TableHead className="sticky top-0 z-10 w-1/2 bg-muted">账号(schema)</TableHead>
                                    <TableHead className="sticky top-0 z-10 bg-muted">密码</TableHead>
                                    <TableHead className="sticky top-0 z-10 w-16 bg-muted">操作</TableHead>
                                  </TableRow>
                                </TableHeader>
                                <TableBody>
                                  <TableRow>
                                    <TableCell className={CELL_EDITING}>
                                      <CellInput className="font-mono" placeholder="新增账号…" value={addAcct.account}
                                        onChange={(e) => setAddAcct((s) => ({ ...s, account: e.target.value }))}
                                        onKeyDown={(e) => { if (e.key === 'Enter') pushAcct() }} />
                                    </TableCell>
                                    <TableCell className={CELL_EDITING}>
                                      <CellInput className="font-mono" placeholder="新增密码…" value={addAcct.password}
                                        onChange={(e) => setAddAcct((s) => ({ ...s, password: e.target.value }))}
                                        onKeyDown={(e) => { if (e.key === 'Enter') pushAcct() }} />
                                    </TableCell>
                                    <TableCell className="text-center">
                                      {/* 账号与密码**都必须填**才能添加:留空的口令会被当成"与账号相同",
                                          于是"没填"和"故意用同名口令"变成同一个动作 —— 前者是漏填,
                                          后者是极少数场景,混在一起的结果是悄悄存下一个不是本意的口令。
                                          disabled 只是第一道;pushAcct 里还有一道(见那里)。 */}
                                      <Button variant="ghost" size="sm" title="添加账号(账号与密码都要填)"
                                        disabled={!addAcct.account.trim() || !addAcct.password.trim()} onClick={pushAcct}>
                                        <Plus className="h-3.5 w-3.5" />
                                      </Button>
                                    </TableCell>
                                  </TableRow>
                                  {curDb.accounts.map((a, j) => (
                                    <TableRow key={j}>
                                      <TableCell className={CELL_EDITING}>
                                        <CellInput className="font-mono" value={a.account}
                                          onChange={(e) => patchAcct(selSsh, j, { account: e.target.value })} />
                                      </TableCell>
                                      <TableCell className={cn(CELL_EDITING, 'relative')}>
                                        {/* type=password:数据库账号口令不该常显在屏幕上（也不该以明文躺在 DOM 里）。
                                            与上面 SSH 口令那一栏同一口径；要看内容时用浏览器/系统的密码提示，而不是把它摊开。 */}
                                        <CellInput className="font-mono" type="password" autoComplete="off" value={a.password}
                                          onChange={(e) => patchAcct(selSsh, j, { password: e.target.value })} />
                                      </TableCell>
                                      <TableCell className="text-center whitespace-nowrap">
                                        <Button variant="ghost" size="sm" title="在服务器侧验证该账号"
                                          disabled={busy !== '' || accProbe?.state === 'testing'}
                                          onClick={() => void verifyAcct(j)}>
                                          <Zap className={cn('h-3.5 w-3.5', accProbe?.i === j && accProbe.state === 'testing' && 'animate-spin')} />
                                        </Button>
                                        <Button variant="ghost" size="sm" title="删除该账号" onClick={() => delAcct(selSsh, j)}>
                                          <Trash2 className="h-3.5 w-3.5" />
                                        </Button>
                                      </TableCell>
                                    </TableRow>
                                  ))}
                                </TableBody>
                              </Table>
                            </div>
                            {/* accProbe 的结果文案已改走 toast;这里只留行内那个转圈图标
                                (在「验证」按钮上),不再因为一段文字把表格顶下去。 */}
                          </div>
                        </>
                      )}
                      </TabsContent>

                      {/* ENT：只读清单 + 同步按钮。不提供任何手工编辑控件 —— 清单的来源
                          只有一个（gzou_t），同步动作也只有一个。 */}
                      <TabsContent value="ents" forceMount className="mt-3 flex min-h-0 flex-1 flex-col space-y-3 overflow-auto data-[state=inactive]:hidden">
                        <div className="flex flex-wrap items-center gap-2 text-[11px] text-muted-foreground">
                          <span>
                            上次同步：{cur.entsSyncedAt
                              ? new Date(cur.entsSyncedAt).toLocaleString('zh-CN')
                              : '从未同步'}
                          </span>
                          <Button size="sm" variant="outline" className="ml-auto h-7"
                            disabled={entsBusy || !cur.host}
                            onClick={() => void syncEnts()}
                            title="从该环境重新读取 ENT 清单">
                            <RefreshCw className={cn('h-3.5 w-3.5', entsBusy && 'animate-spin')} />
                            {entsBusy ? '同步中…' : '从服务器刷新'}
                          </Button>
                        </div>
                        {!cur.ents || cur.ents.length === 0 ? (
                          <div className="py-3 text-xs text-muted-foreground">
                            还没有同步过 ENT 清单。点上面的「从服务器刷新」读一次（需要能连上该环境）。
                          </div>
                        ) : (
                          <div className={cn(TABLE_FRAME, 'min-h-0 flex-1 overflow-auto')}>
                            <Table container={false}>
                              <TableHeader>
                                <TableRow className="hover:bg-transparent">
                                  <TableHead>ENT</TableHead>
                                  <TableHead>账号(schema)</TableHead>
                                </TableRow>
                              </TableHeader>
                              <TableBody>
                                {cur.ents.map((e) => (
                                  <TableRow key={e.ent}>
                                    <TableCell className="font-mono">{e.ent}</TableCell>
                                    <TableCell className="font-mono">
                                      {e.account && e.account !== '-' ? e.account : <span className="text-muted-foreground">未配账号</span>}
                                    </TableCell>
                                  </TableRow>
                                ))}
                              </TableBody>
                            </Table>
                          </div>
                        )}
                        <p className="text-[11px] leading-relaxed text-muted-foreground">
                          ENT 清单只能从服务器同步，不能手工编辑。同步后请到「数据库」页签核对各账号的口令。
                        </p>
                      </TabsContent>
                    </Tabs>
                  </>
                )}
              </Card>
            </div>
          )}

          {/* ============ 数据字典 ============ */}
          {section === 'data-dict' && (
            <>
              {/* 「查询数据源」把数据源选择与「数据同步」合在一张卡里:两者讲的是同一件事 ——
                  本地那份 SQLite 从哪来、查的时候走哪条路。原先分成两张卡,第一张只放一个下拉,
                  第二张才是"这份数据怎么来的",读的人得自己把两处接起来。 */}
              <Card id="card-dict-query" title="查询数据源"
                description="查询数据时走哪里取数。">
                <SettingRow
                  id="query.source"
                  label="数据源"
                  description="在线：直接查环境库。本地：查已同步到本机的副本（需先同步）。"
                  control={
                    <Select
                      value={dict.querySource === '' ? 'online' : dict.querySource}
                      onValueChange={(v) => { setDict((s) => ({ ...s, querySource: v === 'online' ? '' : v })); markDirty('query') }}>
                      <SelectTrigger className="h-7 w-full text-xs"><SelectValue /></SelectTrigger>
                      <SelectContent>
                        <SelectItem value="online">在线（查询时点名环境）</SelectItem>
                        {(sync?.envs ?? []).map((e) => (
                          <SelectItem key={e.name} value={`local:${e.name}`} disabled={!e.exists}>
                            本地（{e.name}{e.exists ? '' : ' · 未同步'}）
                          </SelectItem>
                        ))}
                        {dict.querySource.startsWith('local:') &&
                          !(sync?.envs ?? []).some((e) => `local:${e.name}` === dict.querySource) && (
                          <SelectItem value={dict.querySource}>本地（{dict.querySource.slice(6)}）</SelectItem>
                        )}
                        {dict.querySource !== '' && dict.querySource !== 'online' &&
                          dict.querySource !== 'local' && !dict.querySource.startsWith('local:') && (
                          <SelectItem value={dict.querySource}>在线（{dict.querySource}）</SelectItem>
                        )}
                        {dict.querySource === 'local' && (
                          <SelectItem value="local" disabled>本地（旧值：未指定环境）</SelectItem>
                        )}
                      </SelectContent>
                    </Select>
                  }
                />
                {/* 本地库放哪：只挪**根目录**，各环境仍是 <根>/<环境>.db。
                    不做"每环境一个文件路径"—— 那样命令行与界面容易读到不同的库，
                    而"读到另一个环境的库"和"数据不存在"在输出上分不出来。 */}
                <SettingRow
                  id="dict.dir"
                  label="库根目录（默认）"
                  description={
                    !dict.dictDir.trim()
                      ? `留空 = 缺省目录${sync?.dir ? `：${sync.dir}` : ''}。`
                      : status?.dict.exists
                        ? '目录已存在。'
                        : '目录不存在，同步时会自动创建。'
                  }
                  control={
                    <div className="flex min-w-0 items-center gap-1">
                      <Input className={input} value={dict.dictDir} placeholder={sync?.dir || '留空 = 缺省目录'}
                        onChange={(e) => { setDict((s) => ({ ...s, dictDir: e.target.value })); markDirty('dict') }} />
                      <Button variant="outline" size="sm" className="h-7 shrink-0 px-2 text-[11px]"
                        disabled={pickingDir}
                        onClick={() => void pickDictRoot()}>
                        选择
                      </Button>
                    </div>
                  }
                />
                {dict.querySource === 'local' && (
                  <p className="text-[11px] leading-relaxed text-amber-600 dark:text-amber-400">
                    当前是旧版的「本地」设置，没指定环境；请重新选一个数据源，选完自动保存。
                  </p>
                )}
                {(() => {
                  const m = dict.querySource.match(/^local:(.+)$/)
                  const e = m ? (sync?.envs ?? []).find((x) => x.name === m[1]) : undefined
                  return m && e && !e.exists
                    ? <p className="text-[11px] leading-relaxed text-amber-600 dark:text-amber-400">
                        该环境的本地库还没同步；先点下面「开始同步」，再查本地。
                      </p>
                    : null
                })()}

                {/* 数据同步(原「数据同步」卡片):一个环境一行,每行一个「开始同步」。
                    它必须留在这张卡里 —— 上面选了「本地」就等于声明"我读本地那份",
                    而本地那份正是这张表同步出来的。 */}
                <SectionTitle>数据同步（同步到本机）</SectionTitle>
                {/* 这里原先内联一段失败红字(拉取/同步/停止失败),已改走统一 toast:
                    它出现与消失都会顶动这张卡的高度,而错误详情往往好几行。
                    保留在卡片里的只有**说明性**的一行(下面那条"没有可同步的环境"),
                    那是"当前状态"而不是"刚才那次动作的结果"。 */}
                {sync && sync.envs.length === 0 && (
                  <p className="text-[11px] text-muted-foreground">
                    没有可同步的环境 —— 需要先在「站点管理」为环境挂上数据库连接。
                  </p>
                )}
                {sync && sync.envs.length > 0 && (
                  <Table>
                    <TableHeader>
                      <TableRow className="hover:bg-transparent">
                        <TableHead>环境</TableHead>
                        <TableHead className="w-28">类型</TableHead>
                        <TableHead>地址</TableHead>
                        <TableHead className="w-36">本地库文件</TableHead>
                        <TableHead className="w-28">同步结果</TableHead>
                        <TableHead className="w-44">操作</TableHead>
                      </TableRow>
                    </TableHeader>
                    <TableBody>
                      {sync.envs.map((e) => {
                        return (
                          <TableRow key={e.name} className="hover:bg-transparent">
                            <TableCell className="px-2">
                              {e.name}
                            </TableCell>
                            <TableCell className="px-2">{e.type}</TableCell>
                            <TableCell className="px-2">
                              <span className="block truncate font-mono text-[11px] text-muted-foreground" title={e.address}>{e.address}</span>
                            </TableCell>
                            <TableCell className="px-2">
                              {/* 文件名固定是 <环境>.db；这里能改的只有**目录**。
                                  右键/按钮打开目录选择器，选完写回该环境的 dictDir。 */}
                              <div className="flex items-center gap-1">
                                <span className="min-w-0 flex-1 truncate font-mono text-[11px] text-muted-foreground" title={e.dbPath}>
                                  {e.dbPath.split(/[\\/]/).pop()}
                                </span>
                                <button
                                  type="button"
                                  className="inline-flex h-5 w-5 shrink-0 items-center justify-center rounded-ui text-muted-foreground hover:bg-accent hover:text-foreground"
                                  title={`选择「${e.name}」的库目录`}
                                  disabled={pickingDir}
                                  onClick={() => {
                                    const idx = sshs.findIndex((x) => sshName(x) === e.name)
                                    if (idx < 0) return
                                    void pickEnvDictDir(
                                      e.name, idx,
                                      sshs[idx].dictDir.trim() || dict.dictDir.trim() || sync?.dir || '',
                                    )
                                  }}>
                                  <FolderOpen className="h-3 w-3" />
                                </button>
                              </div>
                            </TableCell>
                            <TableCell className="px-2" title={e.dbPath}>
                              {e.exists
                                ? <span className="text-emerald-600 dark:text-emerald-400">已同步 · {fmtBytes(e.size)}</span>
                                : <span className="text-muted-foreground">未同步</span>}
                            </TableCell>
                            <TableCell className="px-2">
                              {/* 表格里的行内动作一律用 ghost 文本按钮(与账号表、环境动作行一致):
                                  一整列实心主色块会把"表格"读成"一堆按钮",行与行的主次也没了。
                                  ghost 只是没有底色,仍是完整按钮 —— 点击区、禁用态、悬停反馈都在。
                                  「清理」放在主操作之后（破坏性动作离常用按钮远一点），点完要过确认。 */}
                              <div className="flex items-center gap-1 whitespace-nowrap">
                                <Button variant="ghost" size="sm" disabled={syncBusy}
                                  title={`从「${e.name}」同步字典数据到本机`}
                                  onClick={() => void runSync(e.name)}>
                                  开始同步
                                </Button>
                                <Button variant="ghost" size="sm" disabled={syncBusy || !e.exists}
                                  title={e.exists
                                    ? `删除「${e.name}」已同步到本机的字典库（可重新同步）`
                                    : '本机还没有该环境的字典库'}
                                  onClick={() => clearSync(e.name, e.dbPath)}>
                                  清理
                                </Button>
                              </div>
                            </TableCell>
                          </TableRow>
                        )
                      })}
                    </TableBody>
                  </Table>
                )}
                {sync?.job && (sync.job.running || (sync.job.done && closedSyncJob !== syncJobKey)) && (
                  <JobProgress
                    env={sync.job.env}
                    phaseLabel={SYNC_PHASE[sync.job.phase] || sync.job.phase}
                    tag={sync.job.running ? '进行中' : '已结束'}
                    pct={sync.job.phase === 'done' ? 100
                      : sync.job.tableTotal > 0 ? Math.round((sync.job.tableIndex * 100) / sync.job.tableTotal) : undefined}
                    error={sync.job.phase === 'error' ? (sync.job.error || sync.job.message) : undefined}
                    message={sync.job.running ? undefined
                      : (sync.job.phase === 'cancelled' ? sync.job.message
                        : (sync.job.phase === 'done' ? sync.job.message : undefined))}
                    cells={[
                      sync.job.tableTotal > 0 ? `${sync.job.tableIndex}/${sync.job.tableTotal} 表` : '—',
                      sync.job.table || '',
                      sync.job.tableRows > 0 ? `${sync.job.tableRows.toLocaleString()} 行` : '',
                      sync.job.totalRows > 0 ? `共 ${sync.job.totalRows.toLocaleString()} 行` : '',
                      sync.job.elapsed || '',
                    ].filter(Boolean)}
                    stopping={sync.job.phase !== 'error' && sync.job.message === '正在停止…'}
                    onStop={sync.job.running ? () => void stopSync() : undefined}
                    onDismiss={sync.job.running ? undefined : () => setClosedSyncJob(syncJobKey)}
                  />
                )}
                {sync?.job?.backup && <p className="text-[11px] text-muted-foreground">原库已备份:{sync.job.backup}</p>}
                {sync?.job?.warning && <pre className="whitespace-pre-wrap text-[11px] text-amber-600 dark:text-amber-400">{sync.job.warning}</pre>}

                {/* 本地库的落点**只读**:它是个本地缓存文件,位置由服务端算(缺省在数据目录下),
                    让用户在设置页里挑一个路径,除了能把 CLI/Web/查询三边指向不同的库之外没有好处。
                    本地库按环境分文件；这里只读显示库目录。
                    原先这里还跟了一句状态说明(文件在不在、同步会先备份 .bak、位置是否来自配置):
                    那些都是"用户不需要为它做决定"的信息 —— 在不在不影响他点「开始同步」,
                    备份与失败保护是服务端自动行为,位置来源看这个只读值本身也够。 */}
                <InfoRow label="库目录" value={sync?.dir || '—'} />
              </Card>

              <Card id="card-dict-mirror" title="源码镜像"
                description="把该环境的 T100 源码与画面文件拉到本机，供 AI 检索和离线查看。每个环境可单独指定目录。">
                <SettingRow
                  id="mirror.dir"
                  label="镜像根目录（默认）"
                  description={
                    !dict.mirrorDir.trim()
                      ? '留空 = 不设默认根目录；下面每个环境仍可单独指定。都没有的环境不能拉取。'
                      : status?.mirror.exists
                        ? '目录已存在；下面每个环境可单独覆盖。'
                        : '目录不存在，拉取时自动创建；下面每个环境可单独覆盖。'
                  }
                  control={<Input className={input} value={dict.mirrorDir} placeholder="如 D:\t100\mirror"
                    onChange={(e) => { setDict((s) => ({ ...s, mirrorDir: e.target.value })); markDirty('mirror') }} />}
                />
                {/* 服务器侧的归档落点（mirror.tmpDir）**不再出现在这里**：缺省 ${TMPDIR:-/tmp}
                    对正常环境都成立，需要换落点的（/tmp 分区太小、要落到数据盘）手改 config.json
                    或用 `tt file mirror pull --tmp`。少一个需要判断的输入，多一分"打开就能用"。 */}
                {/* 一个环境一行:镜像本来就是**按环境**分开的(每个环境一个镜像目录、一份基线),
                    原先"先在下拉里挑一个环境、再点按钮"把这件事藏进了两步操作里 ——
                    看不出总共有几个环境、各自拉没拉过。改成表之后这些直接摊开。 */}
                {mirror && mirror.envs.length === 0 && (
                  <p className="text-[11px] text-muted-foreground">还没有 SSH 环境,先去「站点管理」添加。</p>
                )}
                {mirror && mirror.envs.length > 0 && (
                  <Table>
                    <TableHeader>
                      <TableRow className="hover:bg-transparent">
                        <TableHead>环境</TableHead>
                        <TableHead className="w-28">状态</TableHead>
                        <TableHead>镜像目录</TableHead>
                        <TableHead className="w-56">操作</TableHead>
                      </TableRow>
                    </TableHeader>
                    <TableBody>
                      {mirror.envs.map((e) => {
                        const busy = !!mirror.job && mirror.job.env === e.name && (mirror.job.running || mirror.job.done)
                        const failed = busy && mirror.job.phase === 'error'
                        const sshIndex = sshs.findIndex((x) => sshName(x) === e.name)
                        const ssh = sshIndex >= 0 ? sshs[sshIndex] : undefined
                        const rowReady = mirrorRowReady(e.name)
                        const rowTitle = !(ssh?.mirrorDir.trim() || dict.mirrorDir.trim())
                          ? '先填全局根目录，或在该环境行单独填镜像目录'
                          : isDirty('hosts') || isDirty('mirror')
                            ? '镜像目录正在自动保存，稍等'
                            : ''
                        return (
                          <TableRow key={e.name} className="hover:bg-transparent">
                            <TableCell className="px-2">
                              {e.name}
                            </TableCell>
                            <TableCell className="px-2">
                              <EnvStatus busy={busy} running={!!mirror.job?.running}
                                idle={e.ready ? '已有镜像' : '未拉取'}
                                error={failed ? (mirror.job.error || mirror.job.message || '失败') : undefined} />
                            </TableCell>
                            <TableCell className={CELL_EDITING}>
                              {/* 这一格与「账号/密码」那两列同一口径:编辑器不画边框、不铺底色,
                                  「正在编辑」由整格那一条 ring 提示 —— 格子里不再套一个输入框。
                                  右侧文件夹按钮是原生选择器的入口 —— 浏览器拿不到绝对路径,只能让本机服务弹框。 */}
                              <div className="flex h-8 min-w-0 items-center">
                                <CellInput
                                  className="min-w-0 flex-1 font-mono text-[11px]"
                                  value={ssh?.mirrorDir || ''}
                                  placeholder={e.path || '留空 = 用上面的根目录'}
                                  title={e.path || '未设置镜像目录'}
                                  onChange={(ev) => {
                                    if (sshIndex < 0) return
                                    patchSsh(sshIndex, { mirrorDir: ev.target.value })
                                  }} />
                                <button
                                  type="button"
                                  className="mr-0.5 inline-flex h-6 w-6 shrink-0 items-center justify-center rounded-ui text-muted-foreground hover:bg-accent hover:text-foreground disabled:opacity-40"
                                  title="选择文件夹"
                                  aria-label="选择文件夹"
                                  disabled={sshIndex < 0 || pickingDir}
                                  onClick={() => void pickMirrorDir(
                                    e.name, sshIndex, ssh?.mirrorDir || e.path || dict.mirrorDir)}>
                                  <FolderOpen className="h-3.5 w-3.5" />
                                </button>
                              </div>
                            </TableCell>
                            <TableCell className="px-2">
                              <div className="flex items-center gap-1 whitespace-nowrap">
                                {/* 同上:都走 ghost 文本按钮。两个动作:
                                    「增量更新」只覆盖服务器上变过的文件,可逆、快,是日常动作;
                                    「全量」整目录替换,连服务器上已删的也一起消失,是修烂镜像的手段。
                                    有基线才让「增量更新」可点 —— 没基线时后端会自己转全量,
                                    那样点"增量"实际做的是全量,名不副实(所以那种情况只剩「全量」)。
                                    去掉 Download 图标:同一格几个按钮,一个带图标一个不带
                                    会让它们看着不是一类东西;动作名已经把事说清了。
                                    「清理」排在最后：破坏性动作离常用按钮远一点，点完还要过确认。 */}
                                <Button variant="ghost" size="sm" disabled={mirrorBusy || !rowReady || !e.ready}
                                  title={!e.ready
                                    ? '还没有本地基线：先用「全量」拉一次，之后才能增量'
                                    : (rowTitle || '只拉服务器上变过的文件；本地其它文件与服务器上已删的文件都不动')}
                                  onClick={() => pullMirror(e.name, false, e.ready)}>
                                  增量更新
                                </Button>
                                <Button variant="ghost" size="sm" disabled={mirrorBusy || !rowReady}
                                  title={rowTitle || '在服务器上重压全部白名单文件，本地整目录替换（服务器上已删的也会消失）'}
                                  onClick={() => pullMirror(e.name, true, e.ready)}>
                                  全量
                                </Button>
                                <Button variant="ghost" size="sm" disabled={mirrorBusy || !e.exists}
                                  title={e.exists
                                    ? `删除「${e.name}」的镜像目录（可重新拉取）`
                                    : '该环境还没有镜像目录'}
                                  onClick={() => clearMirror(e.name, e.path)}>
                                  清理
                                </Button>
                              </div>
                            </TableCell>
                          </TableRow>
                        )
                      })}
                    </TableBody>
                  </Table>
                )}
                {mirror?.job && (mirror.job.running || (mirror.job.done && closedMirrorJob !== mirrorJobKey)) && (
                  <JobProgress
                    env={mirror.job.env}
                    phaseLabel={MIRROR_PHASE[mirror.job.phase] || mirror.job.phase}
                    tag={`${mirror.job.full ? '全量' : '增量'} · ${mirror.job.running ? '进行中' : '已结束'}`}
                    pct={mirrorPct(mirror.job)}
                    error={mirror.job.phase === 'error' ? (mirror.job.error || mirror.job.message) : undefined}
                    message={mirror.job.running ? undefined
                      : (mirror.job.phase === 'cancelled' ? mirror.job.message
                        : (mirror.job.phase === 'done' ? mirror.job.message : undefined))}
                    cells={mirrorCells(mirror.job, mirrorRate)}
                    stopping={mirror.job.phase !== 'error' && mirror.job.message === '正在停止…'}
                    onStop={mirror.job.running ? () => void stopMirror() : undefined}
                    onDismiss={mirror.job.running ? undefined : () => setClosedMirrorJob(mirrorJobKey)}
                  />
                )}
              </Card>

              {/* 开发资料（给 model 的原材料：规格表 + 模板，一行一环境）。
                  本体独立成组件:设置页单文件已经 142 KB,再往里堆就会变成
                  "找一个字段要先滚 3000 行"。这里只留一行渲染。 */}
              <DevDataCard />
            </>
          )}

          {/* ============ DEBUG ============ */}
          {section === 'debug' && (
            <>
              {/* 只剩看门狗一项。
                  其余五项(启动参数模板 / FGLServer / print 上限 / 终端尺寸 / 断点持久化)
                  已从界面移除:它们都有内置默认值(见 internal/config 的 FillDefaults:
                  BBDL…{prog} / 按 SSH 来源 IP / 1000 / 200×50 / 开启),现场几乎不需要改,
                  摆出来只会让人以为"必须调"。
                  ⚠ 但它们的值仍然**原样回传**(见 debugPatchOf 的注释):后端的 PUT 是
                  整节替换 + 字段 omitempty,不回传等于把这些键从 config.json 里删掉。
                  「默认环境」那张卡整张去掉 —— 调试会话不指定环境时继承站点默认
                  (站点管理里那个绿点),这一层覆盖没必要暴露。 */}
              <Card id="card-debug-params" title="调试参数">
                <SettingRow id="debug.watchdogSeconds" label="停站看门狗(秒)"
                  description="停站后超过这么久没响应就断开"
                  control={<Input className={input} type="number" value={dbg.watchdogSeconds || ''} placeholder="1800"
                    onChange={(e) => { setDbg((s) => ({ ...s, watchdogSeconds: Number(e.target.value) || 0 })); markDirty('debug') }} />} />
              </Card>
            </>
          )}

          {/* ============ 技能 ============ */}
          {section === 'plugins' && <PluginsSettings />}
          {section === 'skills' && <SkillsView />}

          {/* ============ 应用设置 ============ */}
          {section === 'app' && (
            <>
              <Card id="card-app-theme" title="外观"
                description="切换后立即生效。">
                <ThemeCards value={theme} onChange={setTheme} />
              </Card>

              <Card id="card-app-service" title="服务"
                description="Desktop 本地私有后端的监听地址；普通浏览器没有访问令牌。">
                <SettingRow id="listen" label="监听地址"
                  description="改完要重启服务才生效。"
                  control={<Input className={input} value={listen} placeholder="127.0.0.1:28670"
                    onChange={(e) => { setListen(e.target.value); markDirty('listen') }} />} />
              </Card>

              <Card id="card-app-install" title="命令行集成"
                description="把 tt.exe 目录加入用户 PATH,之后任意终端可直接敲 tt。只改当前用户,不需管理员。">
                <SettingRow
                  id="app.install"
                  label="用户 PATH"
                  description={
                    !status?.install.supported
                      ? (status?.install.note || '本平台不支持自动写入')
                      : status.install.inUserPath
                        ? '已在用户 PATH 中'
                        : '尚未加入 —— 加完之后新开的终端才能直接敲 tt'
                  }
                  control={
                    <div className="flex items-center gap-1.5">
                      {status?.install.inUserPath ? (
                        <Button variant="outline" size="sm" disabled={installBusy}
                          onClick={() => void doInstall(false)}>
                          <Trash2 className="h-3.5 w-3.5" />{installBusy ? '处理中…' : '从 PATH 移除'}
                        </Button>
                      ) : (
                        <Button size="sm" disabled={installBusy || !status?.install.supported}
                          onClick={() => void doInstall(true)}>
                          <Terminal className="h-3.5 w-3.5" />{installBusy ? '处理中…' : '加入用户 PATH'}
                        </Button>
                      )}
                    </div>
                  }
                />
                {status?.install.exeDir && <InfoRow label="程序目录" value={status.install.exeDir} />}
                {!status?.install.supported && status?.install.manual && (
                  <pre className="overflow-x-auto border border-border bg-muted/30 p-2 text-[11px]">{status.install.manual}</pre>
                )}
              </Card>

              <Card id="card-app-info" title="运行信息">
                <InfoRow label="版本" value={cfg.version || '(未知)'} />
                <InfoRow label="配置文件" value={cfg.config} />
                <InfoRow label="缺省配置位置" value={meta?.defaultConfig || '—'} />
                <InfoRow label="便携模式" value={meta ? (meta.portable ? '是(配置留在程序目录)' : '否') : '—'} />
                <InfoRow label="统一工具目录" value={meta?.toolsHome || '—'} />
                <InfoRow label="配置结构版本" value={meta ? String(meta.schemaVersion) : '—'} />
                <InfoRow label="支持的库类型" value={meta?.supportedTypes?.join(' / ') || '—'} />
                {/* 「默认环境」一行已删:没有默认环境了(环境一律 --env 点名)。 */}
                <InfoRow label="环境数" value={String(cfg.sshs?.length ?? 0)} />
              </Card>

              <PluginSettingsSections />

              <Card id="card-app-update" title="更新"
                description="检查并安装 tt 的新版本。">
                <InfoRow label="当前版本" value={upd?.version || cfg.version || '(未知)'} />
                <InfoRow label="安装形态" value={upd ? `${upd.kind}${upd.canInstall ? '' : '（不让自装）'}` : '—'} />
                <InfoRow label="更新源" value={upd?.source || '—'} />
                {upd?.check && (
                  <InfoRow label="上次检查"
                    value={`${upd.check.latest}${upd.check.newer ? '（有新版本）' : '（已是最新）'} · ${new Date(upd.check.checkedAt).toLocaleString()}`} />
                )}
                {upd?.last && (
                  <InfoRow label="上次升级"
                    value={`${upd.last.phase}${upd.last.target ? ` → ${upd.last.target}` : ''}${upd.last.error ? ` · ${upd.last.error}` : ''}`} />
                )}
                {upd?.skillsDrift && <InfoRow label="技能" value={upd.skillsDrift} />}
                {upd && !upd.canInstall && upd.refusal && (
                  <p className="text-[11px] text-muted-foreground">{upd.refusal}</p>
                )}
                <div className="flex items-center gap-1.5">
                  <Button variant="outline" size="sm" disabled={updBusy !== ''}
                    onClick={() => void doUpdateCheck()}>
                    <RefreshCw className="h-3.5 w-3.5" />{updBusy === 'check' ? '检查中…' : '检查更新'}
                  </Button>
                  {upd?.check?.newer && upd.canInstall && (
                    <Button size="sm" disabled={updBusy !== ''} onClick={() => void doUpdateApply()}>
                      <Download className="h-3.5 w-3.5" />{updBusy === 'apply' ? '交棒中…' : `升级到 ${upd.check.latest}`}
                    </Button>
                  )}
                  {(updBusy !== '' || upd?.check?.newer) && (
                    <span className="text-[11px] text-muted-foreground">
                      {updBusy === 'apply' ? '升级期间本页会断开，之后重新打开即可' : '也可以直接敲 tt update'}
                    </span>
                  )}
                </div>
              </Card>

              <Card id="card-app-cache" title="缓存">
                <p className="text-[11px] text-muted-foreground">
                  可随时清理的缓存：企业快照、源码镜像、查询结果、断点存档。清缓存不会动配置文件。
                </p>
                <InfoRow label="缓存目录" value={status?.cache?.dir || '—'} />
                {(status?.cache?.dirs ?? []).map((d) => (
                  <div key={d.name} className="flex items-center justify-between gap-2 text-[11px]">
                    <span className="font-mono">{d.name}</span>
                    <span className="text-muted-foreground">
                      {d.exists ? `${fmtBytes(d.bytes)} · ${d.files} 个文件` : '无'}
                    </span>
                  </div>
                ))}
                <InfoRow
                  label="共"
                  value={`${fmtBytes(status?.cache?.bytes ?? 0)} · ${status?.cache?.files ?? 0} 个文件`}
                />
                <div className="flex flex-wrap items-center gap-2 pt-1">
                  <Button size="sm" variant="outline" disabled={cacheBusy}
                    onClick={() => void doClearCache()}>
                    <Trash2 className="mr-1 h-3.5 w-3.5" />
                    {cacheBusy ? '清理中…' : '清除缓存'}
                  </Button>
                </div>
                <p className="text-[11px] text-muted-foreground">
                  超过{' '}
                  {Math.max(1, Math.round((status?.cache?.maxAgeHours ?? 168) / 24))} 天的缓存会在启动时自动清理。
                </p>
              </Card>
            </>
          )}
        </div>
      </div>

      {/* 全量拉取 / 开始同步 / 升级 tt 的二次确认:同一套 AlertDialog。
          文案里的换行(desc 里的 \n)由 AlertDialogDescription 的 whitespace-pre-line 呈现。 */}
      <AlertDialog open={ask !== null} onOpenChange={(o) => { if (!o) setAsk(null) }}>
        <AlertDialogContent>
          <AlertDialogHeader>
            <AlertDialogTitle>{ask?.title}</AlertDialogTitle>
            <AlertDialogDescription>{ask?.desc}</AlertDialogDescription>
          </AlertDialogHeader>
          <AlertDialogFooter>
            <AlertDialogCancel>取消</AlertDialogCancel>
            <AlertDialogAction onClick={() => { const a = ask; setAsk(null); a?.run() }}>
              {ask?.confirmText}
            </AlertDialogAction>
          </AlertDialogFooter>
        </AlertDialogContent>
      </AlertDialog>

      {/* 删除环境二次确认 */}
      <AlertDialog open={delTarget !== null} onOpenChange={(o) => { if (!o) setDelTarget(null) }}>
        <AlertDialogContent>
          <AlertDialogHeader>
            <AlertDialogTitle>删除环境「{delTarget !== null ? sshName(sshs[delTarget]) : ''}」?</AlertDialogTitle>
            <AlertDialogDescription>
              该环境的 SSH 连接、登录区域、工作区与数据库账号会一并移除。{'\n'}
              <b>该环境名下的调试录像也会一起删掉，删了无法恢复。</b>{'\n'}
              只是改名不会删录像，录像会跟着搬到新名字下。
            </AlertDialogDescription>
          </AlertDialogHeader>
          <AlertDialogFooter>
            <AlertDialogCancel>取消</AlertDialogCancel>
            <AlertDialogAction onClick={() => void confirmDelSsh()}>删除</AlertDialogAction>
          </AlertDialogFooter>
        </AlertDialogContent>
      </AlertDialog>

      {/* 导入环境:两个来源各占一个 Accordion 分区(默认都展开)。
          用 Dialog 而不是 AlertDialog —— 这里装的是可交互内容(勾选列表),
          点遮罩/按 Esc 就该关掉,那是 Dialog 的语义(AlertDialog 会强制用户先做选择)。 */}
      <Dialog open={disc.open} onOpenChange={(o) => setDisc((d) => ({ ...d, open: o }))}>
        {/* 没有说明段:两个分区的标题自己就说清了来源,再叠一段解释只是噪音。
            去掉 description 后必须显式 aria-describedby={undefined},否则 Radix 会警告缺描述。 */}
        <DialogContent aria-describedby={undefined} className="flex max-h-[min(760px,86vh)] flex-col"
          onDragEnter={onJsonDragEnter} onDragOver={onJsonDragOver}
          onDragLeave={onJsonDragLeave} onDrop={onJsonDrop}>
          <DialogHeader>
            <DialogTitle>导入环境</DialogTitle>
          </DialogHeader>

          <Accordion type="multiple" value={importSections} onValueChange={setImportSections} className="min-h-0 flex-1 overflow-auto">
            <AccordionItem value="designer" className="border-b border-border">
              {/* 刷新按钮与触发行**平级**:塞进 trigger 里会让"刷新"顺带折叠一次分区,
                  而 trigger 是 <button>,里面再套 button 也不是合法结构。 */}
              <div className="flex items-center gap-1">
                <AccordionTrigger
                  className="flex min-w-0 flex-1 items-center gap-1.5 py-2 text-xs font-medium hover:text-foreground/80 [&[data-state=open]>svg]:rotate-180">
                  <AccordionChevron />从 T100 设计器导入
                </AccordionTrigger>
                <Button variant="ghost" size="icon" className="h-6 w-6 shrink-0"
                  title="重新扫描设计器" aria-label="重新扫描设计器"
                  disabled={disc.loading} onClick={loadDiscover}>
                  <RefreshCw className={cn('h-3.5 w-3.5', disc.loading && 'animate-spin')} />
                </Button>
              </div>
              <AccordionContent className="pb-2">
                {disc.loading ? (
                  <div className="flex items-center gap-2 py-4 text-xs text-muted-foreground">
                    <RefreshCw className="h-3.5 w-3.5 animate-spin" />
                    正在扫描设计器的站点清单…
                  </div>
                ) : disc.envs.length === 0 ? (
                  // 没扫到不是错误:把原因原样说给用户,并把查过的路径也列出来(便于自查)
                  <div className="space-y-1.5 py-2">
                    <p className="text-xs text-muted-foreground">{disc.reason || '没有发现可导入的环境。'}</p>
                    {disc.sitesFile && (
                      <p className="font-mono text-[11px] break-all text-muted-foreground">查找位置:{disc.sitesFile}</p>
                    )}
                  </div>
                ) : (
                  <div className="space-y-0.5">
                    {disc.envs.map((e, i) => {
                      const key = discKey(e, i)
                      const dup = existingNames.has(e.name)
                      const disabled = !!e.skipped
                      return (
                        <label key={key}
                          className={cn('flex items-start gap-2 rounded-ui px-1.5 py-1.5',
                            disabled ? 'opacity-50' : 'cursor-pointer hover:bg-accent/50')}>
                          <Checkbox className="mt-0.5" disabled={disabled}
                            checked={!!disc.picked[key] && !disabled}
                            onCheckedChange={(v) => setDisc((d) => ({ ...d, picked: { ...d.picked, [key]: v === true } }))} />
                          <span className="min-w-0 flex-1">
                            <span className="flex flex-wrap items-center gap-1.5">
                              <span className="font-medium">{e.name}</span>
                              {dup && <span className="rounded-ui bg-muted px-1 text-[11px] text-muted-foreground">已存在</span>}
                              {e.folder && <span className="text-[11px] text-muted-foreground">来自文件夹「{e.folder}」</span>}
                            </span>
                            {e.skipped ? (
                              <span className="block text-[11px] text-red-600 dark:text-red-400">{e.skipped}</span>
                            ) : (
                              <span className="block font-mono text-[11px] text-muted-foreground">
                                {e.user}@{e.host}:{e.port}
                                {e.zone ? ` · 区域 ${e.zone}` : ''}
                                {e.workspace ? ` · ${e.workspace}` : ''}
                              </span>
                            )}
                          </span>
                        </label>
                      )
                    })}
                  </div>
                )}
              </AccordionContent>
            </AccordionItem>

            <AccordionItem value="json">
              <AccordionTrigger
                className="flex w-full items-center gap-1.5 py-2 text-xs font-medium hover:text-foreground/80 [&[data-state=open]>svg]:rotate-180">
                <AccordionChevron />从 JSON 导入
              </AccordionTrigger>
              <AccordionContent className="pb-2">
                <input ref={jsonInputRef} type="file" accept=".json,application/json" multiple
                  aria-label="选择 JSON 文件" className="sr-only" onChange={onJsonFileChange} />
                <button type="button" aria-busy={imp.loading}
                  aria-label="选择 JSON 文件，或把 JSON 文件拖到这里"
                  onClick={() => jsonInputRef.current?.click()}
                  className={cn(
                    'flex w-full items-center justify-center gap-2 rounded-ui border border-dashed px-3 py-3 text-left transition-colors',
                    imp.dragging
                      ? 'border-primary bg-primary/10 text-foreground'
                      : 'border-border bg-muted/20 hover:border-ring/70 hover:bg-accent/40',
                  )}>
                  {imp.loading
                    ? <RefreshCw className="h-4 w-4 shrink-0 animate-spin text-muted-foreground" />
                    : <Upload className={cn('h-4 w-4 shrink-0', imp.dragging ? 'text-primary' : 'text-muted-foreground')} />}
                  <span className="min-w-0">
                    <span className="block text-xs font-medium">
                      {imp.loading ? '正在读取 JSON…' : imp.dragging ? '松开即可导入' : '将 JSON 文件拖到这里，或点击选择文件'}
                    </span>
                    {!imp.loading && (
                      <span className="mt-0.5 block text-[11px] font-normal text-muted-foreground">
                        可选择多个文件，也支持全部导出的 JSON 文件
                      </span>
                    )}
                  </span>
                </button>
                {imp.error && (
                  <p className="mt-2 px-1.5 text-[11px] text-red-600 dark:text-red-400">{imp.error}</p>
                )}
                {imp.sites.length > 0 && (
                  <div className="mt-2 space-y-0.5">
                    {imp.sites.map((it) => {
                      const dup = !!it.site && existingNames.has(it.site.name)
                      const disabled = !it.site
                      return (
                        <label key={it.id}
                          className={cn('flex items-start gap-2 rounded-ui px-1.5 py-1.5',
                            disabled ? 'opacity-60' : 'cursor-pointer hover:bg-accent/50')}>
                          <Checkbox className="mt-0.5" disabled={disabled}
                            checked={!!imp.picked[it.id] && !disabled}
                            onCheckedChange={(v) => setImp((s) => ({ ...s, picked: { ...s.picked, [it.id]: v === true } }))} />
                          <span className="min-w-0 flex-1">
                            {it.site ? (
                              <>
                                <span className="flex flex-wrap items-center gap-1.5">
                                  <span className="font-medium">{it.site.name}</span>
                                  {dup && <span className="rounded-ui bg-muted px-1 text-[11px] text-muted-foreground">已存在</span>}
                                  {it.site.db && (
                                    <span className="text-[11px] text-muted-foreground">
                                      含数据库({it.site.db.type === 'kingbase' ? '金仓' : 'Oracle'})
                                    </span>
                                  )}
                                </span>
                                <span className="block font-mono text-[11px] text-muted-foreground">
                                  {it.site.user}@{it.site.host}:{it.site.port}
                                  {it.site.zone ? ` · 区域 ${it.site.zone}` : ''}
                                </span>
                              </>
                            ) : (
                              <span className="block text-[11px] text-red-600 dark:text-red-400">{it.error}</span>
                            )}
                            <span className="block truncate text-[10px] text-muted-foreground/70" title={it.file}>{it.file}</span>
                          </span>
                        </label>
                      )
                    })}
                  </div>
                )}
              </AccordionContent>
            </AccordionItem>
          </Accordion>

          <DialogFooter>
            <Button variant="ghost" size="sm" onClick={() => setDisc((d) => ({ ...d, open: false }))}>取消</Button>
            <Button size="sm" onClick={confirmImport} disabled={disc.loading || imp.loading || importPickedCount() === 0}>
              导入选中{importPickedCount() > 0 ? `(${importPickedCount()})` : ''}
            </Button>
          </DialogFooter>
        </DialogContent>
      </Dialog>

    </div>
  )
}
