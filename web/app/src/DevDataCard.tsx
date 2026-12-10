// 「开发资料」卡片：数据字典分区里的一张卡（共用资料：规格表 + 模板，一行一环境）。
//
// 原先它是一个独立分区（DevDataView）：环境下拉 + 共用资料卡 + 按需资料卡。现在：
//   · 按需资料（按程序成套拉取）不再是界面上的动作 —— `tt dev open` 会自己把那份材料
//     拉进工作区，在设置页再摆一个输入框只会让人以为要手工喂料；
//   · 共用资料并进「数据字典」，与源码镜像/字典库同一套版式：**一行一环境**。
//     "哪个环境拉过、拉到什么程度"直接摊开，不用先在下拉里挑一个环境再猜别的环境。
//
// 行由服务端 `/api/devdata/envs` 给出（按配置里的环境清单），不是前端拿表单自己拼。
//
// 轮询：有任务在跑时 800ms 一次（与源码镜像/字典同步同频），跑完即停。本卡随分区卸载，
// 所以不需要"离开就停手"那套额外判断。
import { useCallback, useEffect, useMemo, useRef, useState } from 'react'
import { Button, Table, TableBody, TableCell, TableHead, TableHeader, TableRow } from '../../shared/ui'
import { Card } from '../../shared/settings'
import { api, type DevDataEnvRow, type DevDataJob } from './api'
import { fmtBytes } from './progress'
import { JobProgress } from './JobProgress'
import { useToast } from './toast'

const POLL_MS = 800

// 阶段名 → 界面文案。后端的 phase 是协议值（connect/table/index/mdl…），
// 直接摆到界面上看不懂；消息文本（"拉取 DZFK_T"）仍以后端给的为准。
const PHASE: Record<string, string> = {
  start: '准备中…', connect: '连接服务器…', table: '拉取规格表…',
  index: '建主键索引…', mdl: '拉取模板…', done: '完成', error: '失败', cancelled: '已停止',
}

// 一个环境的镜像任务（这张表只关心共用资料的同步，fetch 不在这里）。
function mirrorJob(row: DevDataEnvRow): DevDataJob | undefined {
  return (row.jobs ?? []).find((j) => j.kind === 'mirror')
}

export function DevDataCard() {
  const toast = useToast()
  const [rows, setRows] = useState<DevDataEnvRow[]>([])
  const [err, setErr] = useState('')
  // 正在启动动作的环境（只用来禁用按钮，避免连点）。
  const [busy, setBusy] = useState('')
  // 本次挂载期间刚跑完的那条进度（标识 = 环境 + 开始时间）。只在**见过它跑**之后才有值：
  // 状态里会带进程里更早跑完的任务，一进分区就摆一条"已结束"只会让人以为刚发生了什么。
  const [finished, setFinished] = useState('')
  const alive = useRef(true)

  const refresh = useCallback(async () => {
    try {
      const r = await api.devdataEnvs()
      if (!alive.current) return
      setRows(r.envs ?? [])
      setErr('')
    } catch (e: any) {
      if (!alive.current) return
      // 读不到时**不清空**旧数据：那会让界面闪成"未同步"，与"读不到"混淆。
      setErr(e?.message || String(e))
    }
  }, [])

  useEffect(() => {
    alive.current = true
    void refresh()
    return () => { alive.current = false }
  }, [refresh])

  const jobs = useMemo(() => rows.flatMap((r) => {
    const j = mirrorJob(r)
    return j ? [{ env: r.env, job: j }] : []
  }), [rows])
  const running = jobs.filter((x) => x.job.running)
  const runningCount = running.length

  useEffect(() => {
    if (runningCount === 0) return
    const t = window.setInterval(() => { void refresh() }, POLL_MS)
    return () => window.clearInterval(t)
  }, [runningCount, refresh])

  // 任务收尾时给一句结果（成功/取消/失败三种语气），并把进度块留在下面等用户收起。
  const seen = useRef<Set<string>>(new Set())
  useEffect(() => {
    for (const { env, job } of jobs) {
      if (job.running) { seen.current.add(env); continue }
      if (!seen.current.has(env)) continue
      seen.current.delete(env)
      setFinished(`${env}|${job.startedAt || ''}`)
      if (job.phase === 'done') toast.success(job.message || `${env} 同步完成`)
      else if (job.phase === 'cancelled') toast.info(`${env} 已停止`)
      else if (job.phase === 'error') toast.error(`${env} 同步失败`, { description: job.error || job.message })
    }
  }, [jobs, toast])

  const start = async (env: string, only?: 'dict' | 'mdl') => {
    setBusy(env)
    try {
      await api.devdataMirror(env, only ? { only } : undefined)
      // 先记下"这条是这次点的"：任务可能在第一次 status 之前就结束了（连不上服务器
      // 几百毫秒就失败），不先记的话界面既没有进度块也没有结果提示 —— 点了同步像没反应。
      seen.current.add(env)
      await refresh()
    } catch (e: any) {
      toast.error('同步共用资料失败', { description: e?.message || String(e) })
    } finally { setBusy('') }
  }

  /** 停止：不二次确认（这个动作本身就是"撤销误点"），后端取消是异步的，靠轮询反馈。 */
  const stop = async (env: string) => {
    try {
      await api.devdataStop(env, 'mirror')
      await refresh()
    } catch (e: any) {
      toast.error('停止失败', { description: e?.message || String(e) })
    }
  }

  // 进度块：在跑的每个环境一条；刚跑完的那条留到用户收起（或下一次任务开始）。
  const finishedJob = finished
    ? jobs.find((x) => `${x.env}|${x.job.startedAt || ''}` === finished)
    : undefined

  return (
    <Card id="card-dict-devdata" title="开发资料"
      description="拉取规格表与模板到本机，供 AI 读取蓝图和画面规格。每个环境各一份。">
      {err && <p className="text-[11px] text-red-600 dark:text-red-400">读取失败：{err}</p>}
      {rows.length === 0 && !err && (
        <p className="text-[11px] text-muted-foreground">还没有配置环境（在「站点管理」里添加）。</p>
      )}
      {rows.length > 0 && (
        <Table>
          <TableHeader>
            <TableRow className="hover:bg-transparent">
              <TableHead>环境</TableHead>
              <TableHead className="w-20">规格表</TableHead>
              <TableHead className="w-28">模板</TableHead>
              <TableHead className="w-20">占用</TableHead>
              <TableHead className="w-28">上次同步</TableHead>
              <TableHead className="w-48">操作</TableHead>
            </TableRow>
          </TableHeader>
          <TableBody>
            {rows.map((row) => {
              const dict = row.dict
              const mdl = row.mdl
              const bytes = (dict?.size ?? 0) + (mdl?.bytes ?? 0)
              const job = mirrorJob(row)
              return (
                <TableRow key={row.env} className="hover:bg-transparent">
                  <TableCell className="px-2">
                    <span className="block truncate" title={row.dir || row.env}>{row.env}</span>
                    {row.error && (
                      <span className="block truncate text-[11px] text-red-600 dark:text-red-400"
                        title={row.error}>读取失败</span>
                    )}
                  </TableCell>
                  <TableCell className="px-2" title={dict && dict.skipped > 0 ? `${dict.skipped} 张表体积过大已跳过` : undefined}>
                    {dict && dict.tables > 0 ? `${dict.tables} 张` : '—'}
                  </TableCell>
                  <TableCell className="px-2">
                    {mdl && mdl.templateCount > 0 ? `${mdl.templateCount} 个` : '—'}
                  </TableCell>
                  <TableCell className="px-2">{bytes > 0 ? fmtBytes(bytes) : '—'}</TableCell>
                  <TableCell className="px-2" title={(dict?.syncedAt || mdl?.syncedAt) || undefined}>
                    {fmtTime(dict?.syncedAt || mdl?.syncedAt)}
                  </TableCell>
                  <TableCell className="px-2">
                    {/* 行内动作一律 ghost 文本按钮（与账号表、环境动作行一致）。
                        「停止」只在真的在跑的那一行出现：同一格既放"同步"又放"停止"会让人
                        分不清它现在到底在跑还是空闲。 */}
                    {job?.running ? (
                      <Button variant="ghost" size="sm" onClick={() => void stop(row.env)}
                        title={`停止「${row.env}」的同步`}>
                        停止
                      </Button>
                    ) : (
                      <div className="flex items-center gap-1 whitespace-nowrap">
                        <Button variant="ghost" size="sm" disabled={busy !== ''}
                          onClick={() => void start(row.env)}>同步</Button>
                        <Button variant="ghost" size="sm" disabled={busy !== ''}
                          onClick={() => void start(row.env, 'dict')}>仅规格表</Button>
                        <Button variant="ghost" size="sm" disabled={busy !== ''}
                          onClick={() => void start(row.env, 'mdl')}>仅模板</Button>
                      </div>
                    )}
                  </TableCell>
                </TableRow>
              )
            })}
          </TableBody>
        </Table>
      )}
      {running.map(({ env, job }) => (
        <JobProgress key={`${env}|${job.startedAt || ''}`}
          env={env} phaseLabel={phaseLabel(job)}
          tag={job.message === '正在停止…' ? '正在停止' : '进行中'}
          pct={jobPct(job)}
          cells={jobCells(job, true)}
          stopping={job.message === '正在停止…'}
          onStop={() => void stop(env)}
        />
      ))}
      {finishedJob && (
        <JobProgress key={finished}
          env={finishedJob.env} phaseLabel={phaseLabel(finishedJob.job)}
          tag="已结束"
          pct={finishedJob.job.phase === 'done' ? 100 : jobPct(finishedJob.job)}
          error={finishedJob.job.phase === 'error' ? (finishedJob.job.error || finishedJob.job.message) : undefined}
          message={finishedJob.job.phase === 'error' ? undefined : finishedJob.job.message}
          cells={jobCells(finishedJob.job)}
          onDismiss={() => setFinished('')}
        />
      )}
    </Card>
  )
}

/** 阶段文案：跑到哪一步（进度消息本身在 cells 里，不在这里重复）。 */
function phaseLabel(job: DevDataJob): string {
  return PHASE[job.phase] || '处理中…'
}

/** 进度：按"已完成 / 总数"算（总数未知时给 undefined，界面显示 — 而不是假的 0%）。 */
function jobPct(job: DevDataJob): number | undefined {
  return job.total > 0 ? Math.round((job.done * 100) / job.total) : undefined
}

/** 数值行：当前动作、进度、耗时。裸值，不写前缀标签。 */
function jobCells(job: DevDataJob, withMessage = false): string[] {
  return [
    withMessage ? job.message : '',
    job.total > 0 ? `${job.done}/${job.total}` : '',
    job.elapsed || '',
  ].filter(Boolean)
}

/** 时间显示：manifest 里是 RFC3339，界面上只要"哪天几点"。 */
function fmtTime(s?: string): string {
  if (!s) return '—'
  const d = new Date(s)
  if (Number.isNaN(d.getTime())) return s
  const p = (n: number) => String(n).padStart(2, '0')
  return `${d.getFullYear()}-${p(d.getMonth() + 1)}-${p(d.getDate())} ${p(d.getHours())}:${p(d.getMinutes())}`
}
