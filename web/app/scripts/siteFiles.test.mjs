// 站点 JSON 上传/全部导出的前端 API 契约（纯 Node，不连后端）：
//   1. 导入用 FormData 直接上传文件，不手写 application/json（否则会丢 multipart boundary）；
//   2. 全部导出走同一导出端点，显式带 all:true；
//   3. 普通 JSON 请求仍保留原来的 Content-Type。
import assert from 'node:assert/strict'

import { api } from '../src/api'

const calls = []
let reply = { ok: true }
globalThis.fetch = async (url, init = {}) => {
  calls.push({ url: String(url), init })
  return new Response(JSON.stringify(reply), {
    status: 200,
    headers: { 'Content-Type': 'application/json' },
  })
}

// 1) 导入：多个文件放进 files 字段，Content-Type 留给浏览器带 boundary
{
  calls.length = 0
  reply = {
    ok: true,
    sites: [
      { id: '0', file: 'one.json', site: { name: '甲', host: '10.0.0.1', port: 22, user: 'u', password: 'p' } },
      { id: '1', file: 'two.json', error: '缺少服务器地址(host)' },
    ],
  }
  const files = [
    new File(['{"name":"甲"}'], 'one.json', { type: 'application/json' }),
    new File(['{"name":"乙"}'], 'two.json', { type: 'application/json' }),
  ]
  const got = await api.importSites(files)
  assert.equal(got.sites.length, 2)
  assert.equal(calls.length, 1)
  assert.equal(calls[0].url, '/api/hosts/import')
  assert.equal(calls[0].init.method, 'POST')
  assert.equal(calls[0].init.headers, undefined, 'FormData 不能套 application/json')
  assert.ok(calls[0].init.body instanceof FormData, '导入体必须是 FormData')
  const uploaded = calls[0].init.body.getAll('files')
  assert.equal(uploaded.length, 2)
  assert.deepEqual(uploaded.map((f) => f.name), ['one.json', 'two.json'])
  assert.equal(await uploaded[0].text(), '{"name":"甲"}')
  assert.equal(await uploaded[1].text(), '{"name":"乙"}')
  console.log('OK 1) 导入直接上传 JSON 文件（FormData，多文件）')
}

// 2) 全部导出：同一端点 + all:true，普通 JSON 请求头照旧
{
  calls.length = 0
  reply = { ok: true, path: 'C:\\exports\\tt-sites.json', bytes: 120, count: 3 }
  const got = await api.exportAllSites({ dir: 'C:\\exports' })
  assert.equal(got.count, 3)
  assert.equal(calls.length, 1)
  assert.equal(calls[0].url, '/api/hosts/export')
  assert.equal(calls[0].init.method, 'POST')
  assert.equal(calls[0].init.headers['Content-Type'], 'application/json')
  assert.deepEqual(JSON.parse(calls[0].init.body), { dir: 'C:\\exports', all: true })
  console.log('OK 2) 全部导出显式请求 all:true')
}

// 3) 原有 JSON 请求不回归
{
  calls.length = 0
  reply = { config: 'x', sshs: [], listen: '', debug: {}, query: {}, mirror: {}, dict: {}, sync: {}, tdev: {}, version: 'test' }
  await api.settings()
  assert.equal(calls[0].url, '/api/hosts')
  assert.equal(calls[0].init.headers['Content-Type'], 'application/json')
  console.log('OK 3) 普通 JSON 请求仍带 Content-Type: application/json')
}

console.log('\n全部通过：站点 JSON 上传/导出 API 3 组判定')
