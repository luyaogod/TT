// 设置页「技能 → 分发」：范围行 + 五平台矩阵 + 安装/卸载。
//
// 页面刻意只留三块：范围行、矩阵、底部计数 + 安装/卸载。没有图例、没有说明段、
// 没有版本号：勾选状态就代表“这个平台该不该有它”，点安装就是覆盖。
import { useCallback, useEffect, useMemo, useState } from 'react'
import { AlertCircle, Check, Minus, RefreshCw } from 'lucide-react'
import {
  api, type SkillDeployResult, type SkillMatrixRow, type SkillsOverview, type SkillTargetState,
} from './api'
import {
  Badge, Button, Table, TableBody, TableCell, TableHead, TableHeader, TableRow,
} from '../../shared/ui'
import {
  AlertDialog, AlertDialogAction, AlertDialogCancel, AlertDialogContent,
  AlertDialogDescription, AlertDialogFooter, AlertDialogHeader, AlertDialogTitle,
} from '../../shared/ui-radix'
import { useToast } from './toast'
import { cn } from '../../shared/utils'

const PROJECT_KEY = 'tt.skills.project'
const SCOPE_KEY = 'tt.skills.scope'

type Scope = 'project' | 'global'

const key = (target: string, skill: string) => target + '::' + skill

function savedProject(): string {
  try { return localStorage.getItem(PROJECT_KEY) || '' } catch { return '' }
}

function rememberProject(project: string) {
  try { localStorage.setItem(PROJECT_KEY, project) } catch { /* 隐私模式/禁用存储：不影响本次 */ }
}

// 默认范围是**全局**：技能装到用户目录（各项目共用）是绝大多数人的用法，
// 项目范围要先挑一个项目目录才有意义。这里以前把"没存过"当成 project ——
// 于是换机、清过 %APPDATA%（升级/重装）之后第一眼看到的页签是「项目」，
// 与「默认全局」的直觉对不上（用户 2026-11-14 反馈"有时候是项目"）。
// 只有用户**显式**选过 project 才记住 project。
function savedScope(): Scope {
  try { return localStorage.getItem(SCOPE_KEY) === 'project' ? 'project' : 'global' } catch { return 'global' }
}

function rememberScope(scope: Scope) {
  try { localStorage.setItem(SCOPE_KEY, scope) } catch { /* 忽略 */ }
}

/** 首次进入的勾选：有清单按清单；没有清单就替用户把 `.agents` + 已检测平台全勾上。 */
function initialPicked(data: SkillsOverview): Set<string> {
  const avail = new Set(data.skills.filter((s) => s.available).map((s) => s.id))
  const out = new Set<string>()
  for (const t of data.targets) {
    for (const name of t.skills) {
      if (avail.has(name)) out.add(key(t.id, name))
    }
  }
  if (!data.manifest) {
    for (const t of data.targets) {
      if (t.id !== 'agents' && !t.detected) continue
      for (const s of data.skills) {
        if (s.available) out.add(key(t.id, s.id))
      }
    }
  }
  return out
}

export function SkillsDeploy() {
  const toast = useToast()
  const [data, setData] = useState<SkillsOverview | null>(null)
  const [picked, setPicked] = useState<Set<string>>(new Set())
  const [loading, setLoading] = useState(true)
  const [busy, setBusy] = useState(false)
  const [err, setErr] = useState('')
  const [picking, setPicking] = useState(false)
  const [scope, setScope] = useState<Scope>(savedScope)
  const [confirm, setConfirm] = useState<{ removals: { target: string; skill: string }[]; targets: { id: string; skills: string[] }[] } | null>(null)
  const [uninstallOpen, setUninstallOpen] = useState(false)

  const load = useCallback(async (project?: string, wantScope?: Scope) => {
    const nextScope = wantScope ?? savedScope()
    setLoading(true)
    setErr('')
    try {
      const r = await api.skillsOverview(nextScope === 'global' ? undefined : project, nextScope)
      setData(r)
      setScope(r.scope)
      rememberScope(r.scope)
      if (r.scope === 'project') rememberProject(r.project)
      setPicked(initialPicked(r))
    } catch (e: any) {
      setErr(e?.message || String(e))
    } finally {
      setLoading(false)
    }
  }, [])

  useEffect(() => { void load(savedProject() || undefined, savedScope()) }, [load])

  const avail = useMemo(() => (data?.skills ?? []).filter((s) => s.available), [data])

  if (loading && !data) {
    return <div className="px-1 py-6 text-[11px] text-muted-foreground">加载中…</div>
  }
  if (err && !data) {
    return (
      <div className="space-y-2 rounded-ui border border-border p-3">
        <div className="flex items-start gap-2 text-[11px] text-red-600 dark:text-red-400">
          <AlertCircle className="mt-0.5 h-3.5 w-3.5 shrink-0" />
          <span className="break-all">{err}</span>
        </div>
        <Button size="sm" variant="outline" onClick={() => void load(savedProject() || undefined, scope)}>
          <RefreshCw className="h-3.5 w-3.5" />重试
        </Button>
        <Button size="sm" variant="ghost" onClick={() => {
          if (scope === 'global') {
            rememberScope('project')
            setScope('project')
            void load(savedProject() || undefined, 'project')
            return
          }
          try { localStorage.removeItem(PROJECT_KEY) } catch { /* 忽略 */ }
          void load(undefined, 'project')
        }}>{scope === 'global' ? '切回本项目' : '用当前目录'}</Button>
      </div>
    )
  }
  if (!data) return null

  const toggle = (t: SkillTargetState, s: SkillMatrixRow) => {
    if (!s.available) return
    setPicked((prev) => {
      const next = new Set(prev)
      const k = key(t.id, s.id)
      if (next.has(k)) next.delete(k)
      else next.add(k)
      return next
    })
  }

  const toggleColumn = (t: SkillTargetState) => {
    setPicked((prev) => {
      const next = new Set(prev)
      const all = avail.length > 0 && avail.every((s) => next.has(key(t.id, s.id)))
      for (const s of avail) {
        const k = key(t.id, s.id)
        if (all) next.delete(k)
        else next.add(k)
      }
      return next
    })
  }

  const selTargets = data.targets.filter((t) => avail.some((s) => picked.has(key(t.id, s.id)))).length
  const selSkills = avail.filter((s) => data.targets.some((t) => picked.has(key(t.id, s.id)))).length

  const availNames = new Set(avail.map((s) => s.id))
  const removals = data.targets.flatMap((t) => t.skills
    .filter((n) => availNames.has(n) && !picked.has(key(t.id, n)))
    .map((n) => ({ target: t.id, skill: n })))
  const removable = data.targets.flatMap((t) => t.skills
    .filter((n) => availNames.has(n))
    .map((n) => ({ target: t.id, skill: n })))

  const buildTargets = () => data.targets.map((t) => ({
    id: t.id,
    skills: avail.filter((s) => picked.has(key(t.id, s.id))).map((s) => s.id),
  }))

  const run = async (targets: { id: string; skills: string[] }[], mode: 'install' | 'uninstall' = 'install') => {
    if (busy) return
    setBusy(true)
    try {
      const r: SkillDeployResult = await api.skillsDeploy(data.project, targets, data.scope)
      const files = r.written.reduce((n, w) => n + (w.files?.length || 0), 0)
      const removed = r.removed.length
      if (mode === 'uninstall') {
        toast.success(`已卸载 ${removed} 个技能`)
      } else {
        toast.success(`已安装：写入 ${files} 个文件` + (removed ? `，删除 ${removed} 个` : ''))
      }
      await load(data.project, data.scope)
    } catch (e: any) {
      toast.error(e?.message || String(e))
    } finally {
      setBusy(false)
    }
  }

  const install = () => {
    const targets = buildTargets()
    if (removals.length > 0) {
      setConfirm({ removals, targets })
      return
    }
    void run(targets)
  }

  const uninstall = () => {
    if (removable.length === 0) return
    setUninstallOpen(true)
  }

  const pickProjectDir = async () => {
    if (busy || picking) return
    setPicking(true)
    try {
      const r = await api.pickDir(data.project, '选择项目目录')
      if (!r.canceled && r.path) await load(r.path, data.scope)
    } catch (e: any) {
      toast.error('打开目录选择器失败', { description: e?.message || String(e) })
    } finally {
      setPicking(false)
    }
  }

  const targetName = (id: string) => data.targets.find((t) => t.id === id)?.dir || id

  const tri = (t: SkillTargetState) => {
    if (avail.length === 0) return 'off'
    const n = avail.filter((s) => picked.has(key(t.id, s.id))).length
    return n === 0 ? 'off' : n === avail.length ? 'on' : 'ind'
  }

  return (
    <div className="space-y-3">
      <div className="flex flex-wrap items-center gap-2">
        <div className="inline-flex items-center gap-0.5 rounded-ui border border-border p-0.5">
          {(['global', 'project'] as const).map((s) => (
            <button key={s} type="button" disabled={busy || loading}
              title={s === 'global' ? '用户目录：所有项目共用' : '当前项目'}
              onClick={() => {
                if (busy || s === scope) return
                setScope(s)
                rememberScope(s)
                setConfirm(null)
                void load(s === 'global' ? undefined : (savedProject() || undefined), s)
              }}
              className={cn(
                'rounded-[4px] px-2.5 py-0.5 text-[11px] transition-colors disabled:opacity-50',
                scope === s ? 'bg-secondary text-foreground' : 'text-muted-foreground hover:text-foreground',
              )}>
              {s === 'project' ? '项目' : '全局'}
            </button>
          ))}
        </div>
        {scope === 'project' && (
          <>
            <code className="max-w-[560px] truncate rounded-ui border border-border bg-muted/40 px-1.5 py-0.5 font-mono text-[11px]"
              title={data.project}>{data.project}</code>
            <Button size="sm" variant="outline" disabled={busy || picking} onClick={() => void pickProjectDir()}>更换</Button>
          </>
        )}
      </div>

      {data.officialError && (
        <div className="flex items-start gap-2 rounded-ui border border-red-500/40 p-2 text-[11px] text-red-600 dark:text-red-400">
          <AlertCircle className="mt-0.5 h-3.5 w-3.5 shrink-0" />
          <span className="break-all">{data.officialError}</span>
        </div>
      )}

      <Table className="min-w-[800px] text-[11px]">
        <TableHeader>
          <TableRow>
            <TableHead className="w-[220px] align-top">
              <div className="px-2 py-1.5 text-muted-foreground">技能</div>
            </TableHead>
            {data.targets.map((t) => (
              <TableHead key={t.id} className="min-w-[116px] align-top"
                title={t.detected ? '已存在' : '未检测到；勾选后安装会创建目录'}>
                <div className="px-2 py-1.5">
                  <div className="flex items-center gap-1.5">
                    <span className={cn('size-1.5 rounded-full', t.detected ? 'bg-emerald-500' : 'bg-muted-foreground/40')} />
                    <span className="text-[11px] font-medium text-foreground">{t.name}</span>
                  </div>
                  <div className="mt-0.5 truncate font-mono text-[10px] font-normal text-muted-foreground" title={t.dir}>{t.dir}</div>
                  <button type="button" onClick={() => toggleColumn(t)} title="全选 / 清空"
                    className="mt-1 flex w-full items-center justify-center text-muted-foreground hover:text-foreground">
                    <CheckBox checked={tri(t)} />
                  </button>
                </div>
              </TableHead>
            ))}
          </TableRow>
        </TableHeader>
        <TableBody>
          {data.skills.map((s) => (
            <TableRow key={s.id}>
              <TableCell className="w-[220px] whitespace-normal">
                <div className="px-2 py-1.5">
                  <div className="flex items-center gap-1.5">
                    <code className="truncate font-mono text-[11px] text-foreground" title={s.name}>{s.name}</code>
                    {!s.available && <Badge tone="red">不可用</Badge>}
                  </div>
                  {!s.available && s.why && (
                    <div className="mt-0.5 line-clamp-2 text-[10px] leading-4 text-muted-foreground">{s.why}</div>
                  )}
                </div>
              </TableCell>
              {data.targets.map((t) => {
                const on = picked.has(key(t.id, s.id))
                return (
                  <TableCell key={t.id} className="p-0 text-center">
                    <button type="button" disabled={!s.available} onClick={() => toggle(t, s)}
                      title={s.available ? (on ? '取消勾选：安装时删除' : '勾选：安装时写入') : s.why}
                      className="flex h-7 w-full items-center justify-center hover:bg-muted/40 disabled:cursor-not-allowed">
                      <CheckBox checked={on ? 'on' : 'off'} disabled={!s.available} />
                    </button>
                  </TableCell>
                )
              })}
            </TableRow>
          ))}
        </TableBody>
      </Table>

      {data.skills.length === 0 && (
        <div className="text-[11px] text-muted-foreground">没有可用技能</div>
      )}

      <div className="flex flex-wrap items-center justify-between gap-2">
        <span className="text-[11px] text-muted-foreground">
          已选 {selTargets} 个平台 · {selSkills} 个技能
          {removals.length > 0 && <span className="ml-2 text-red-600 dark:text-red-400">将删除 {removals.length} 个</span>}
        </span>
        <div className="flex items-center gap-1.5">
          <Button size="sm" variant="ghost" onClick={uninstall}
            disabled={busy || loading || removable.length === 0}
            title={`卸载当前范围的全部技能（${removable.length}）`}
            className="px-1.5 text-muted-foreground hover:text-red-600 dark:hover:text-red-400">
            卸载
          </Button>
          <Button size="sm" onClick={install} disabled={busy || loading || !!data.officialError || (selTargets === 0 && removals.length === 0)}>
            {busy ? '安装中…' : '安装'}
          </Button>
        </div>
      </div>

      <AlertDialog open={confirm !== null} onOpenChange={(o) => { if (!o) setConfirm(null) }}>
        <AlertDialogContent>
          <AlertDialogHeader>
            <AlertDialogTitle>安装会删除 {confirm?.removals.length} 个目录</AlertDialogTitle>
            <AlertDialogDescription>
              这些条目在清单里，是 TT 装的；取消勾选后安装会删掉它们。
            </AlertDialogDescription>
          </AlertDialogHeader>
          <div className="max-h-40 overflow-auto rounded-ui border border-border p-2 font-mono text-[11px] text-muted-foreground">
            {confirm?.removals.map((r) => (
              <div key={r.target + '::' + r.skill}>{targetName(r.target)}/{r.skill}</div>
            ))}
          </div>
          <AlertDialogFooter>
            <AlertDialogCancel>取消</AlertDialogCancel>
            <AlertDialogAction onClick={() => { const c = confirm; setConfirm(null); if (c) void run(c.targets) }}>
              继续安装
            </AlertDialogAction>
          </AlertDialogFooter>
        </AlertDialogContent>
      </AlertDialog>

      <AlertDialog open={uninstallOpen} onOpenChange={setUninstallOpen}>
        <AlertDialogContent>
          <AlertDialogHeader>
            <AlertDialogTitle>卸载 {removable.length} 个技能？</AlertDialogTitle>
            <AlertDialogDescription>
              将删除清单里记录的目录，不影响其它内容。
            </AlertDialogDescription>
          </AlertDialogHeader>
          <div className="max-h-40 overflow-auto rounded-ui border border-border p-2 font-mono text-[11px] text-muted-foreground">
            {removable.map((r) => (
              <div key={r.target + '::' + r.skill}>{targetName(r.target)}/{r.skill}</div>
            ))}
          </div>
          <AlertDialogFooter>
            <AlertDialogCancel>取消</AlertDialogCancel>
            <AlertDialogAction className="bg-destructive text-white hover:bg-destructive/90"
              onClick={() => {
                setUninstallOpen(false)
                void run(data.targets.map((t) => ({ id: t.id, skills: [] })), 'uninstall')
              }}>
              卸载
            </AlertDialogAction>
          </AlertDialogFooter>
        </AlertDialogContent>
      </AlertDialog>
    </div>
  )
}

/** 自绘勾选框：整格可点，不依赖 Radix 的 16px 命中区。 */
function CheckBox({ checked, disabled }: { checked: 'on' | 'off' | 'ind'; disabled?: boolean }) {
  return (
    <span className={cn(
      'flex size-3.5 shrink-0 items-center justify-center rounded-[2px] border',
      disabled
        ? 'border-input/50 opacity-40'
        : checked === 'on'
          ? 'border-primary bg-primary text-primary-foreground'
          : checked === 'ind'
            ? 'border-primary bg-primary/20 text-primary'
            : 'border-input bg-transparent',
    )}>
      {checked === 'on' && <Check className="size-2.5" strokeWidth={3} />}
      {checked === 'ind' && <Minus className="size-2.5" strokeWidth={3} />}
    </span>
  )
}
