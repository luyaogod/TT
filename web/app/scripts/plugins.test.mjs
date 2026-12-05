// 插件前端贡献的检查项（纯 Node，不连后端、不需要浏览器）：
//   1. #plugin/<route> 的解析与 hash 回写；未知/停用必须落到显式错误页；
//   2. 菜单顺序（按标题，稳定）与“只列已启用”；
//   3. 管理面拒绝清单与两条受控桥路径；
//   4. 消息桥的授权：nonce、来源、未知类型、重放、跨插件、已销毁；
//   5. 体量上限：> 1 MiB 或 > 5000 行都必须显式回 error，不静默缓冲；
//   6. iframe 的 sandbox 只给 allow-scripts。
//
// 与其它 check:* 一样：由 esbuild 打成一个临时脚本再交给 Node 跑，
// 所以被加载的模块（routing / plugins / pluginBridge / pluginProtocol）顶层不能碰 DOM。
import assert from 'node:assert/strict'
import { readFileSync } from 'node:fs'

import { isPluginRoute, isSettingsSection, parseRoute, routeHash, routeView, settingsHash, SETTINGS_SECTIONS } from '../src/routing'
import {
  CAPABILITY_LABELS,
  capabilityLabel,
  contributionLabels,
  doctorSummary,
  grantsPayload,
  logsSummary,
  needsEnvSelection,
  pluginStatus,
  sortIssues,
  ungrantedPermissions,
} from '../src/pluginAdmin'
import {
  DENIED_ADMIN_PATHS,
  isDeniedAdminPath,
  normalizeHostApiMethod,
  normalizePluginRpcPath,
  normalizePlugins,
  pluginHostApiBridgePath,
  pluginMenuItems,
  pluginRPCBridgePath,
  pluginUIPath,
  resolvePluginPage,
} from '../src/plugins'
import { PluginBridge } from '../src/pluginBridge'
import {
  BRIDGE_PROTOCOL,
  BRIDGE_VERSION,
  MAX_MESSAGE_BYTES,
  MAX_RESPONSE_ROWS,
} from '../src/pluginProtocol'

// ---------------------------------------------------------------------------
// 1) 路由
// ---------------------------------------------------------------------------
{
  assert.deepEqual(parseRoute('#plugin/demo'), { kind: 'plugin', route: 'demo' })
  assert.deepEqual(parseRoute('#plugin/demo?from=deep'), { kind: 'plugin', route: 'demo' })
  assert.deepEqual(parseRoute('#plugin/demo/'), { kind: 'plugin', route: 'demo' })
  assert.equal(parseRoute('#plugin/Demo').kind, 'plugin-error', '大写必须拒')
  assert.equal(parseRoute('#plugin/').kind, 'plugin-error', '空 route 必须拒')
  assert.equal(parseRoute('#plugin/demo/extra').kind, 'plugin-error', '多余的段必须拒')
  assert.equal(parseRoute('#pluginx/demo').kind, 'home', '不是插件路由')
  assert.equal(isPluginRoute('demo-page'), true)
  assert.equal(isPluginRoute('demo_page'), false)
  assert.equal(routeHash({ kind: 'plugin', route: 'demo' }, 'sites'), '#plugin/demo')
  assert.equal(routeView({ kind: 'plugin', route: 'demo' }), 'plugin')
  assert.equal(routeView({ kind: 'plugin-error', route: 'x', reason: 'malformed' }), 'plugin')
  console.log('OK 1) #plugin/<route> 解析、回写与失败形态')
}

// ---------------------------------------------------------------------------
// 2) 未知 / 停用 → 显式错误，不回退
// ---------------------------------------------------------------------------
{
  const plugins = normalizePlugins({
    ok: true,
    plugins: [
      { id: 'com.example.on', version: '1.2.3', enabled: true, route: 'on', routeTitle: '可用页面',
        ui: [{ slot: 'page', id: 'on', route: 'on', title: '可用页面', entry: 'client.js' }] },
      { id: 'com.example.off', version: '0.1.0', enabled: false, route: 'off', routeTitle: '停用页面',
        ui: [{ slot: 'page', id: 'off', route: 'off', title: '停用页面', entry: 'client.js' }] },
      { id: 'com.example.cli', version: '1.0.0', enabled: true, namespace: 'x' }, // 没有页面贡献
    ],
  })
  // 没有 page 贡献的插件（只出 nav/statusbar 之类）**保留**在描述符里 ——
  // 它可能仍有槽位贡献，丢掉等于静默不显示。但它的 route 为空，所以：
  //   - 不进菜单（pluginMenuItems 只看有 page 槽位的）；
  //   - 任何 `#plugin/<route>` 都解析不到它（route 是空串）。
  assert.equal(plugins.length, 3, '只贡献槽位的插件也要进描述符（只是没有 route）')
  const cliOnly = plugins.find((p) => p.id === 'com.example.cli')
  assert.equal(cliOnly.route, '', '没有 page 的插件 route 为空')
  assert.equal(pluginMenuItems(plugins).filter((p) => p.enabled).length, 1, '没有 page 的插件不进菜单（停用的也不进）')
  const ok = resolvePluginPage('on', plugins)
  assert.equal(ok.kind, 'ok')
  assert.equal(ok.plugin.title, '可用页面')

  const unknown = resolvePluginPage('nope', plugins)
  assert.equal(unknown.kind, 'error')
  assert.equal(unknown.reason, 'unknown')

  const disabled = resolvePluginPage('off', plugins)
  assert.equal(disabled.kind, 'error')
  assert.equal(disabled.reason, 'disabled')
  assert.equal(disabled.plugin.route, 'off', '错误页要能说出是哪个插件')
  console.log('OK 2) 未知 / 停用各自落显式错误，不静默回退')
}

// ---------------------------------------------------------------------------
// 3) 菜单顺序与过滤
// ---------------------------------------------------------------------------
{
  // 菜单条目要求**显式声明 page 槽位**（3c46636 之后：route 字段只表示"有页面"，
  // 真正决定是否进菜单的是 contributions.ui 里那条 slot=page）。夹具按这个形态给。
  const page = (route) => [{ slot: 'page', id: route, route, title: route, entry: 'client.js' }]
  const plugins = normalizePlugins([
    { id: 'com.example.beta', version: '1', enabled: true, route: 'beta', routeTitle: 'Beta', ui: page('beta') },
    { id: 'com.example.alpha', version: '1', enabled: true, route: 'alpha', routeTitle: 'Alpha', ui: page('alpha') },
    { id: 'com.example.off', version: '1', enabled: false, route: 'off', routeTitle: 'Alpha', ui: page('off') },
  ])
  assert.deepEqual(pluginMenuItems(plugins).map((p) => p.route), ['alpha', 'beta'])
  assert.deepEqual(pluginMenuItems([...plugins].reverse()).map((p) => p.route), ['alpha', 'beta'],
    '输入顺序变化不影响菜单顺序')

  // 同名时按 route 兜底，仍然是确定的
  const tie = normalizePlugins([
    { id: 'com.example.two', version: '1', enabled: true, route: 'zzz', routeTitle: '同名', ui: page('zzz') },
    { id: 'com.example.one', version: '1', enabled: true, route: 'aaa', routeTitle: '同名', ui: page('aaa') },
  ])
  assert.deepEqual(pluginMenuItems(tie).map((p) => p.route), ['aaa', 'zzz'])
  console.log('OK 3) 菜单只列已启用，按标题稳定排序')
}

// ---------------------------------------------------------------------------
// 4) 管理面拒绝清单 / 受控桥路径
// ---------------------------------------------------------------------------
{
  for (const p of DENIED_ADMIN_PATHS) {
    assert.equal(isDeniedAdminPath(p), true, `应拒绝 ${p}`)
    assert.equal(isDeniedAdminPath(p + '/sub'), true, `应拒绝 ${p}/sub`)
  }
  assert.equal(isDeniedAdminPath('/api/status'), true, '/api 整棵树都不给桥用')
  assert.equal(isDeniedAdminPath('/api/hostsfoo'), true, '/api 前缀本身就不允许')
  assert.equal(isDeniedAdminPath('/apix/hosts'), false, '不是 /api 段')
  assert.equal(isDeniedAdminPath('/plugins/com.example.ui/ui/'), false)

  const host = pluginHostApiBridgePath('com.example.ui', 'tt.host.v1.ProfilesService/List')
  assert.equal(host, '/plugins/com.example.ui/hostrpc/tt.host.v1.ProfilesService/List')
  assert.ok(!host.includes('/api/'), 'Host API 不走 /api/')
  assert.equal(pluginHostApiBridgePath('com.example.ui', '/api/hosts'), null)
  assert.equal(pluginHostApiBridgePath('com.example.ui', 'tt.host.v1.ProfilesService/../../api'), null)
  assert.equal(normalizeHostApiMethod('tt.host.v1.DBSessionService/Query'), 'tt.host.v1.DBSessionService/Query')
  assert.equal(normalizeHostApiMethod('tt.host.v1.EvilService/Query'), null)

  assert.equal(pluginRPCBridgePath('com.example.ui', '/echo'), '/plugins/com.example.ui/rpc/echo')
  assert.equal(pluginRPCBridgePath('com.example.ui', '/api/plugins'), null, '管理面路径不代理')
  assert.equal(pluginRPCBridgePath('com.example.ui', '/../api/hosts'), null, '路径穿越必须拒')
  assert.equal(pluginRPCBridgePath('com.example.ui', '//evil.test/x'), null, '协议相对地址必须拒')
  assert.equal(normalizePluginRpcPath('/v1/echo'), '/v1/echo')

  assert.equal(pluginUIPath('com.example.ui'), '/plugins/com.example.ui/ui/')
  assert.equal(pluginUIPath('../evil'), null)
  console.log(`OK 4) 拒绝清单覆盖 ${DENIED_ADMIN_PATHS.length} 条管理端点，两条桥路径都不经过 /api/`)
}

// ---------------------------------------------------------------------------
// 消息桥测试脚手架
// ---------------------------------------------------------------------------
let seq = 0

function fakeFrame() {
  const posted = []
  const win = {
    postMessage(message, targetOrigin) {
      posted.push({ message, targetOrigin })
    },
  }
  return { frame: { contentWindow: win }, win, posted }
}

function envelope(init, type, extra = {}) {
  seq += 1
  return {
    protocol: BRIDGE_PROTOCOL,
    v: BRIDGE_VERSION,
    type,
    id: `msg-${seq}`,
    session: init.session,
    nonce: init.nonce,
    ts: Date.now(),
    ...extra,
  }
}

function hostRequest(init, extra = {}) {
  return envelope(init, 'host.request', {
    reqId: `host-${seq}`,
    method: 'tt.host.v1.ProfilesService/List',
    payload: {},
    ...extra,
  })
}

function rpcRequest(init, extra = {}) {
  return envelope(init, 'rpc.request', {
    reqId: `rpc-${seq}`,
    path: '/echo',
    payload: {},
    ...extra,
  })
}

function makeBridge(transport = {}) {
  const calls = { host: [], rpc: [] }
  const errors = []
  const full = {
    hostApi: async (call) => {
      calls.host.push(call)
      return transport.hostApi ? transport.hostApi(call) : { ok: true }
    },
    pluginRPC: async (call) => {
      calls.rpc.push(call)
      return transport.pluginRPC ? transport.pluginRPC(call) : { ok: true }
    },
  }
  const bridge = new PluginBridge({
    pluginId: 'com.example.ui',
    route: 'demo',
    transport: full,
    onError: (e) => errors.push(e),
  })
  const fake = fakeFrame()
  assert.equal(bridge.attach(fake.frame), true, 'attach 应成功')
  const init = fake.posted[0].message
  assert.equal(init.type, 'init')
  assert.equal(init.pluginId, 'com.example.ui', 'init 绑定的是父页面认定的 id')
  assert.equal(fake.posted[0].targetOrigin, '*', '不透明源只能用 targetOrigin="*"')
  assert.ok(init.nonce && init.nonce.length >= 32, 'init 必须带随机 nonce')
  return { bridge, calls, errors, ...fake, init }
}

// ---------------------------------------------------------------------------
// 5) nonce 不匹配：静默拒绝，不触达网络
// ---------------------------------------------------------------------------
{
  const ctx = makeBridge()
  const req = hostRequest(ctx.init)
  req.nonce = 'ffffffffffffffff'
  const d = ctx.bridge.handleMessage({ source: ctx.win, data: req })
  assert.equal(d.accepted, false)
  assert.equal(d.code, 'UNAUTHORIZED')
  assert.equal(ctx.calls.host.length, 0, 'nonce 不匹配不得发起 Host API 调用')
  assert.equal(ctx.errors.length, 0, '未认证消息不往界面上画')
  ctx.bridge.destroy()
  console.log('OK 5) nonce 不匹配被拒，且不触发网络/界面')
}

// ---------------------------------------------------------------------------
// 6) 伪造 event.source：别的窗口不能借这个 iframe 的身份
// ---------------------------------------------------------------------------
{
  const ctx = makeBridge()
  const d = ctx.bridge.handleMessage({ source: { other: true }, data: hostRequest(ctx.init) })
  assert.equal(d.accepted, false)
  assert.equal(d.code, 'UNAUTHORIZED')
  assert.equal(ctx.calls.host.length, 0)
  ctx.bridge.destroy()
  console.log('OK 6) event.source 伪造被拒')
}

// ---------------------------------------------------------------------------
// 7) 未知消息类型：丢弃 + 可见错误 + 回 error
// ---------------------------------------------------------------------------
{
  const ctx = makeBridge()
  const d = ctx.bridge.handleMessage({ source: ctx.win, data: envelope(ctx.init, 'host.evil') })
  assert.equal(d.accepted, false)
  assert.equal(d.code, 'UNKNOWN_TYPE')
  assert.equal(ctx.errors.length, 1)
  assert.equal(ctx.errors[0].code, 'UNKNOWN_TYPE')
  const reply = ctx.posted.find((p) => p.message.type === 'error')
  assert.ok(reply, '应向 iframe 回一条 error')
  assert.equal(reply.message.error.code, 'UNKNOWN_TYPE')
  ctx.bridge.destroy()
  console.log('OK 7) 未知类型丢弃并可见报错')
}

// ---------------------------------------------------------------------------
// 8) 重放：同一条消息 id 第二次必须拒
// ---------------------------------------------------------------------------
{
  const ctx = makeBridge()
  const req = hostRequest(ctx.init)
  assert.equal(ctx.bridge.handleMessage({ source: ctx.win, data: req }).accepted, true)
  await ctx.bridge.flush()
  const again = ctx.bridge.handleMessage({ source: ctx.win, data: req })
  assert.equal(again.accepted, false)
  assert.equal(again.code, 'REPLAY')
  assert.equal(ctx.calls.host.length, 1, '重放不得触发第二次调用')
  ctx.bridge.destroy()
  console.log('OK 8) 重放消息被拒')
}

// ---------------------------------------------------------------------------
// 9) 跨插件：消息里自称的 pluginId 不参与授权
// ---------------------------------------------------------------------------
{
  const ctx = makeBridge()
  const req = hostRequest(ctx.init, { pluginId: 'com.evil.plugin' })
  assert.equal(ctx.bridge.handleMessage({ source: ctx.win, data: req }).accepted, true)
  await ctx.bridge.flush()
  assert.equal(ctx.calls.host.length, 1)
  assert.equal(ctx.calls.host[0].pluginId, 'com.example.ui', '调用只认父页面绑定的 id')
  assert.equal(ctx.calls.host[0].method, 'tt.host.v1.ProfilesService/List')
  ctx.bridge.destroy()
  console.log('OK 9) iframe 自报的 pluginId 被忽略，调用绑定真实 id')
}

// ---------------------------------------------------------------------------
// 10) 入站消息 > 1 MiB：显式拒绝
// ---------------------------------------------------------------------------
{
  const ctx = makeBridge()
  const req = hostRequest(ctx.init, { payload: { blob: 'x'.repeat(MAX_MESSAGE_BYTES + 32) } })
  const d = ctx.bridge.handleMessage({ source: ctx.win, data: req })
  assert.equal(d.accepted, false)
  assert.equal(d.code, 'PAYLOAD_TOO_LARGE')
  assert.equal(ctx.calls.host.length, 0, '超限消息不得触达网络')
  const reply = ctx.posted.find((p) => p.message.type === 'error')
  assert.ok(reply)
  assert.equal(reply.message.error.code, 'PAYLOAD_TOO_LARGE')
  ctx.bridge.destroy()
  console.log('OK 10) 大于 1 MiB 的消息被拒并显式回报')
}

// ---------------------------------------------------------------------------
// 11) 响应 > 5000 行：显式 error，不发 response
// ---------------------------------------------------------------------------
{
  const rows = Array.from({ length: MAX_RESPONSE_ROWS + 1 }, (_, i) => ({ values: [String(i)] }))
  const ctx = makeBridge({ hostApi: async () => ({ columns: ['n'], rows, rowCount: rows.length }) })
  assert.equal(ctx.bridge.handleMessage({ source: ctx.win, data: hostRequest(ctx.init) }).accepted, true)
  await ctx.bridge.flush()
  assert.equal(ctx.calls.host.length, 1)
  assert.ok(!ctx.posted.some((p) => p.message.type === 'host.response'), '超行数不得发 response')
  const reply = ctx.posted.find((p) => p.message.type === 'error')
  assert.ok(reply)
  assert.equal(reply.message.error.code, 'TOO_MANY_ROWS')
  assert.equal(ctx.errors.at(-1).code, 'TOO_MANY_ROWS')
  ctx.bridge.destroy()
  console.log('OK 11) 超过 5000 行的响应被拒，不缓冲后照发')
}

// ---------------------------------------------------------------------------
// 12) 响应 > 1 MiB：显式 error
// ---------------------------------------------------------------------------
{
  const ctx = makeBridge({ hostApi: async () => ({ ok: true, blob: 'x'.repeat(MAX_MESSAGE_BYTES + 1) }) })
  assert.equal(ctx.bridge.handleMessage({ source: ctx.win, data: hostRequest(ctx.init) }).accepted, true)
  await ctx.bridge.flush()
  assert.ok(!ctx.posted.some((p) => p.message.type === 'host.response'))
  const reply = ctx.posted.find((p) => p.message.type === 'error')
  assert.ok(reply)
  assert.equal(reply.message.error.code, 'PAYLOAD_TOO_LARGE')
  ctx.bridge.destroy()
  console.log('OK 12) 大于 1 MiB 的响应被拒')
}

// ---------------------------------------------------------------------------
// 13) cancel：中断在途请求，回 CANCELLED
// ---------------------------------------------------------------------------
{
  let started = false
  const ctx = makeBridge({
    hostApi: (call) => new Promise((_, reject) => {
      started = true
      call.signal.addEventListener('abort', () => reject(new Error('aborted')))
    }),
  })
  const req = hostRequest(ctx.init)
  assert.equal(ctx.bridge.handleMessage({ source: ctx.win, data: req }).accepted, true)
  assert.equal(started, true)
  const cancel = envelope(ctx.init, 'cancel', { reqId: req.reqId })
  assert.equal(ctx.bridge.handleMessage({ source: ctx.win, data: cancel }).accepted, true)
  await ctx.bridge.flush()
  const reply = ctx.posted.find((p) => p.message.type === 'error')
  assert.ok(reply)
  assert.equal(reply.message.error.code, 'CANCELLED')
  ctx.bridge.destroy()
  console.log('OK 13) cancel 中断在途请求并回 CANCELLED')
}

// ---------------------------------------------------------------------------
// 14) 已销毁的 iframe：之后任何消息都拒
// ---------------------------------------------------------------------------
{
  const ctx = makeBridge()
  ctx.bridge.destroy()
  const d = ctx.bridge.handleMessage({ source: ctx.win, data: hostRequest(ctx.init) })
  assert.equal(d.accepted, false)
  assert.equal(d.code, 'DESTROYED')
  assert.equal(ctx.calls.host.length, 0)
  console.log('OK 14) 已销毁 iframe 的消息被拒')
}

// ---------------------------------------------------------------------------
// 15) sandbox 只给 allow-scripts
// ---------------------------------------------------------------------------
{
  const source = readFileSync(new URL('../src/PluginView.tsx', import.meta.url), 'utf8')
  const match = source.match(/sandbox="([^"]*)"/)
  assert.ok(match, 'PluginView 必须给 iframe 设 sandbox')
  assert.equal(match[1], 'allow-scripts')
  assert.ok(!/sandbox="[^"]*allow-same-origin/.test(source), '不能给 allow-same-origin')
  assert.ok(!/sandbox="[^"]*allow-top-navigation/.test(source), '不能给顶层导航')
  assert.ok(!/sandbox="[^"]*allow-popups/.test(source), '不能给弹窗')
  console.log('OK 15) iframe sandbox 只有 allow-scripts')
}

// ---------------------------------------------------------------------------
// 16) 设置页「插件管理」：分区接线 + 管理视图的纯逻辑
// ---------------------------------------------------------------------------
{
  // 分区必须同时在类型（isSettingsSection）、左树清单与 SettingsView 的渲染里。
  assert.equal(parseRoute('#settings/plugins').section, 'plugins', '#settings/plugins 必须落插件管理')
  assert.equal(isSettingsSection('plugins'), true)
  assert.equal(routeHash({ kind: 'settings' }, 'plugins'), '#settings/plugins')
  const section = SETTINGS_SECTIONS.find((s) => s.key === 'plugins')
  assert.equal(section?.label, '插件管理')
  const settingsSrc = readFileSync(new URL('../src/SettingsView.tsx', import.meta.url), 'utf8')
  assert.ok(settingsSrc.includes("from './PluginsSettings'"), 'SettingsView 必须 import PluginsSettings')
  assert.ok(settingsSrc.includes("section === 'plugins' && <PluginsSettings />"), 'plugins 分区必须渲染 PluginsSettings')

  // 状态徽标：degraded 优先；启用但没运行态 = 已启用；停用 = 未启用。
  assert.deepEqual(pluginStatus({ id: 'p', version: '1', enabled: true, state: 'degraded' }),
    { label: '降级', tone: 'red' })
  assert.deepEqual(pluginStatus({ id: 'p', version: '1', enabled: true, state: 'running' }),
    { label: '运行中', tone: 'green' })
  assert.deepEqual(pluginStatus({ id: 'p', version: '1', enabled: true }),
    { label: '已启用', tone: 'green' })
  assert.deepEqual(pluginStatus({ id: 'p', version: '1', enabled: false, state: 'running' }),
    { label: '未启用', tone: 'gray' })

  // 贡献面：四类各一条；没有贡献时给一句说明而不是空白。
  assert.deepEqual(contributionLabels({
    id: 'com.example.demo', version: '1', enabled: true,
    namespace: 'demo', hasService: true, route: 'demo', skillDirs: ['skills/a', 'skills/b'],
  }), ['CLI tt demo', '常驻服务', '页面 #plugin/demo', '技能 × 2'])
  assert.deepEqual(contributionLabels({ id: 'p', version: '1', enabled: true }), ['（无贡献）'])

  // 声明 ≠ 授权：只把没授予的列出来（启用面板默认勾选的就是这些）。
  assert.deepEqual(ungrantedPermissions({
    id: 'p', version: '1', enabled: false,
    permissions: ['profiles.list', 'db.connect'], capabilities: ['profiles.list'],
  }), ['db.connect'])
  assert.deepEqual(ungrantedPermissions({
    id: 'p', version: '1', enabled: false, permissions: ['profiles.list'], capabilities: ['profiles.list'],
  }), [])

  // 授权选择：去重 + 排序；没有能力时环境必须被丢掉（后端会拒"只给环境"）。
  assert.equal(needsEnvSelection([]), false)
  assert.equal(needsEnvSelection(['profiles.list']), true)
  assert.deepEqual(grantsPayload(['db.connect', 'profiles.list', 'db.connect'], ['prod', 'test', 'prod']),
    { capabilities: ['db.connect', 'profiles.list'], envs: ['prod', 'test'] })
  assert.deepEqual(grantsPayload([], ['prod']), { capabilities: [], envs: [] })
  assert.deepEqual(grantsPayload([' profiles.list '], ['']), { capabilities: ['profiles.list'], envs: [] })

  // 能力标签：认识的给功能名，不认识的原样露出后端标识。
  assert.equal(capabilityLabel('profiles.list'), CAPABILITY_LABELS['profiles.list'])
  assert.equal(capabilityLabel('future.capability'), 'future.capability')

  // 自检结论：error 排前面（同级保持后端顺序），数量说人话。
  assert.deepEqual(sortIssues([
    { severity: 'warning', code: 'W1', message: 'w' },
    { severity: 'error', code: 'E1', message: 'e' },
    { severity: 'warning', code: 'W2', message: 'w2' },
  ]).map((i) => i.code), ['E1', 'W1', 'W2'])
  assert.equal(doctorSummary(0), '没有发现问题')
  assert.equal(doctorSummary(3), '3 个问题')

  // 日志行数：截断时必须说出来。
  assert.equal(logsSummary({ count: 42 }), '42 行')
  assert.ok(logsSummary({ count: 500, truncated: true }).includes('截断'))
  console.log('OK 16) 设置页插件管理：分区接线、状态/贡献/授权/自检/日志的纯逻辑')
}

// ---------------------------------------------------------------------------
// 17) 环境页 Tab：wslogs 旧键保留（服务信息查询）、wstest 新增（集成服务检测）
// ---------------------------------------------------------------------------
{
  assert.deepEqual(parseRoute('#env/109prd/wslogs'), { kind: 'env', env: '109prd', tab: 'wslogs' })
  assert.deepEqual(parseRoute('#env/109prd/wstest'), { kind: 'env', env: '109prd', tab: 'wstest' })
  // 缺 tab / 未知 tab 都回落 create（不猜）
  assert.deepEqual(parseRoute('#env/109prd'), { kind: 'env', env: '109prd', tab: 'create' })
  assert.deepEqual(parseRoute('#env/109prd/nope'), { kind: 'env', env: '109prd', tab: 'create' })
  assert.equal(routeView({ kind: 'env', env: 'x', tab: 'wstest' }), 'wstest')
  assert.equal(routeView({ kind: 'env', env: 'x', tab: 'wslogs' }), 'wslogs')
  assert.equal(routeHash({ kind: 'env', env: '109prd', tab: 'wstest' }, 'sites'), '#env/109prd/wstest')
  console.log('OK 17) 环境页 Tab：wslogs 旧键保留、wstest 新增')
}

// ---------------------------------------------------------------------------
// 18) 设置页分区：#settings/devdata 深链可达（anti-regression）
//
// 「开发资料」是与「数据字典」并列的独立分区：路由键、左树条目、深链三者必须同时成立。
// 只加页面不加路由键 → 深链静默落回站点管理；只加路由键不加条目 → 左树里点不到。
// ---------------------------------------------------------------------------
{
  assert.equal(isSettingsSection('devdata'), true, 'devdata 必须是合法分区键')
  assert.deepEqual(parseRoute('#settings/devdata'), { kind: 'settings', section: 'devdata' })
  assert.equal(settingsHash('devdata'), '#settings/devdata')
  assert.equal(routeHash({ kind: 'settings', section: 'devdata' }, 'devdata'), '#settings/devdata')
  // 分区顺序：开发资料紧跟数据字典
  const keys = SETTINGS_SECTIONS.map((s) => s.key)
  assert.equal(keys.indexOf('devdata'), keys.indexOf('data-dict') + 1, '开发资料应紧跟数据字典')
  assert.equal(SETTINGS_SECTIONS.find((s) => s.key === 'devdata')?.label, '开发资料')
  // 其余分区与默认值不变（新增分区不能改变它们的深链与默认落点）
  assert.deepEqual(keys, ['sites', 'data-dict', 'devdata', 'skills', 'plugins', 'debug', 'app'])
  assert.deepEqual(parseRoute('#settings/nope'), { kind: 'settings' })
  console.log('OK 18) 设置页分区：#settings/devdata 深链可达，其余分区不变')
}

console.log('\n全部通过：插件路由 / 菜单 / 拒绝清单 / 消息桥 / 设置页管理 / 环境页 Tab / 设置页分区共 18 组判定')
