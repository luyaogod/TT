# web — TT Desktop 内部渲染层

一套供 Desktop 窗口内加载的单页应用 + 一套共享设计件。用 npm 的工作区组织（根是
`web/`，workspace 唯一成员是 `app/`）。TT 只保留 Desktop 作为产品入口，本目录不是
可独立部署或供浏览器访问的网页版。

```
web/
├─ package.json        工作区根：构建与检查的入口脚本
├─ app/                唯一 SPA（调试工作台 + 统一设置页）
├─ shared/             设计系统与共享件，被 app 以相对路径引用
```

## 与后端的关系

- **产物被后端内嵌**：构建输出到 `web/dist`，由后端编译时嵌进二进制；只有 Desktop
  私有后端（带本次启动令牌）挂载它，普通 `tt serve` 不提供浏览器界面。
- **挂载前缀是 `/debug/`**：它决定资源 URL 与浏览器路由前缀。
  **产出目录与它无关** —— 产出直接落在 `dist` 根，不再套一层子目录。
- 产物目录里有一个**占位文件**，让后端在没有前端产物时也能构建通过；未注入渲染资源
  的二进制没有 Desktop 界面，也不会回退到浏览器工作台。

## 开发模式

不再提供 Vite 浏览器开发服务器。开发时在 Desktop 壳内运行：先 `npm run build`，
再按 [desktop/README.md](../desktop/README.md) 的「跑起来」用 `npm run dev` 打开
Electron；由 Go 私有后端加载 `web/dist`，需要时用 `TT_WEB_DIR` 临时指向磁盘产物。

## 两条纪律

1. **类型检查在构建里**，不在检查项里：`npm run build` 会先做一次全量类型检查再打包。
2. **检查项跑在 Node 里**（不启动浏览器）—— 所以 `src/` 里那些纯函数模块必须能在
   没有 DOM 的环境下被加载。这条约束决定了几个模块的写法（见 [app/src](./app/src/README.md)）。

## 判据

```bash
cd web && npm run check:app     # 五项检查：词法 / 大纲 / 状态容器 / 进度 / 插件桥
cd web && npm run build         # 含类型检查
```

## 细节去哪

- SPA 的构建配置与脚本 → [app/README.md](./app/README.md)
- 应用源码的结构 → [app/src/README.md](./app/src/README.md)
- 设计系统与共享件 → [shared/README.md](./shared/README.md)
- Node 侧的检查脚本与夹具 → [app/scripts/README.md](./app/scripts/README.md)
