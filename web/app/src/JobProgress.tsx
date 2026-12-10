// 长跑任务的进度块(源码镜像 / 字典同步 / 开发资料的共用资料三处共用)。
//
// 三类任务的"进度量"不是同一种东西:镜像按**字节**走,字典同步按**表**走,开发资料按
// **文件/表**走。所以进度条只认一个 pct(由调用方按各自的量算好),下面那行数值由 pct
// 规则无关的 cells 描述符给出 —— 想显示什么就写什么,不必让这个组件认识三种任务的字段。
//
// 数值行刻意**不带描述性标签**("已传输:" / "文件数:" / "网络速度:" 这类):
// 单位本身已经把含义说清(B/s 是速度、`a / b` 是总量、后面带 s 是秒数),
// 再给每个数配个词只会把一行塞满,真正要看的数字被埋进文字里。
import type { ReactNode } from 'react'
import { AlertCircle, CheckCircle2, X } from 'lucide-react'
import { Button } from '../../shared/ui'
import { Progress } from '../../shared/ui-radix'
import { cn } from '../../shared/utils'

export function JobProgress({ env, phaseLabel, tag, pct, cells, error, message, stopping, onStop, onDismiss }: {
  env: string; phaseLabel: string
  /** 右上角的小标记(增量/全量、进行中/已结束) */
  tag?: string
  /** 0-100。算不出来(总量未知)时传 undefined:百分比显示为 —,不假装 0% */
  pct?: number
  /** 数值行:**裸值,不写前缀标签**。按"先看什么"从左到右排 */
  cells: ReactNode[]
  error?: string; message?: string
  /** 已经在停但还没停完(后端取消是异步的:SFTP 读到下一个分片才返回) */
  stopping?: boolean
  /** 有它才显示「停止」。取消后不该只是把按钮变灰 —— 要点得动,并由 stopping 反馈 */
  onStop?: () => void
  /** 跑完之后才给:收起这条进度(数据照旧,下一个任务会重新出现) */
  onDismiss?: () => void
}) {
  const failed = !!error
  const known = pct != null
  const v = Math.max(0, Math.min(100, pct ?? 0))
  return (
    <div className="rounded-ui border border-border bg-muted/20 p-2">
      <div className="mb-1.5 flex items-center gap-2 text-xs">
        <span className="font-medium">{env}</span>
        <span className="text-muted-foreground">{phaseLabel}</span>
        <div className="ml-auto flex items-center gap-2">
          {onStop && (
            // 停止放在这一行的最右:它作用的对象就是这条进度(误点拉取后想收手)
            <Button variant="outline" size="sm" className="h-6 px-2 text-[11px]"
              disabled={stopping} onClick={onStop}>
              {stopping ? '正在停止…' : '停止'}
            </Button>
          )}
          {tag && <span className="text-[11px] text-muted-foreground">{tag}</span>}
          {onDismiss && (
            <button onClick={onDismiss} title="收起这条进度"
              className="flex h-5 w-5 items-center justify-center rounded-ui text-muted-foreground transition-colors hover:bg-accent hover:text-foreground">
              <X className="h-3.5 w-3.5" />
            </button>
          )}
        </div>
      </div>
      {/* 失败时把填充改成 destructive:进度条是这一块里唯一的视觉主体,
          出错还留着主色填充会让人以为还在正常跑。
          总量未知(服务器还在量/刚开始打包)时百分比写 —:与其画一根假的 0%,
          不如让下面那行"已打包 xx MB"自己说明进展。 */}
      <Progress value={v} barClassName={failed ? 'bg-destructive' : undefined} />
      <div className="mt-1.5 flex flex-wrap items-center gap-x-3 gap-y-1 text-[11px] text-muted-foreground">
        <span className="font-mono text-foreground">{known ? `${v}%` : '—'}</span>
        {cells.map((c, i) => <span key={i} className="font-mono">{c}</span>)}
      </div>
      {/* 失败时也必须画这一行：error 与 message 是两条互斥的出路（失败给原因、成功给结果），
          只看 message 的话失败原因永远不会显示 —— 只剩一根红条和"失败"两个字。 */}
      {(message || error) && (
        <p className={cn('mt-1.5 flex items-center gap-1 text-xs',
          failed ? 'text-red-600 dark:text-red-400' : 'text-emerald-600 dark:text-emerald-400')}>
          {failed ? <AlertCircle className="h-3.5 w-3.5" /> : <CheckCircle2 className="h-3.5 w-3.5" />}
          {error || message}
        </p>
      )}
    </div>
  )
}
