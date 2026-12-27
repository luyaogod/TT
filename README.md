# TT Desktop（T100 开发工具）
<!-- ALL-CONTRIBUTORS-BADGE:START - Do not remove or modify this section -->
[![All Contributors](https://img.shields.io/badge/all_contributors-3-orange.svg?style=flat-square)](#contributors-)
<!-- ALL-CONTRIBUTORS-BADGE:END -->

TT 是用于开发鼎捷数智旗下的大型 ERP 系统（T100）所构建的开发工具。
**TT Desktop 是唯一受支持的产品入口**：图形工作台、设置页和调试能力都运行在
Desktop 窗口内；桌面版内置 `tt` 命令行能力，供内置 CLI、技能、插件命令和 Agent 使用。

---

## 安装

参考 https://github.com/luyaogod/TT/releases —— 每个版本只发布两个 Desktop 产物（Windows x64）：

- 桌面安装版
    - 下载 `TT-Desktop-<版本>-x64-Setup.exe`，双击安装，不需要管理员，装完双击「TT Desktop」即可
    - 第一次打开直接进工作台，在「设置」里连上 T100 环境就能开工（技能与命令行也在那里装）
- 桌面免安装版
    - 下载 `TT-Desktop-<版本>-x64.zip`，解压即用；配置与安装版一样保存在 `%APPDATA%\tt`

TT 已不再发布独立的 CLI 安装版 / 便携包，也不再提供浏览器访问的网页版工作台。
需要命令行时，在 Desktop 的「设置 → 应用设置」把内置 `tt.exe` 所在目录加入用户 PATH，
之后可在终端或 Agent 中运行 `tt`。内置 CLI 的 `tt serve` 只提供供本机命令使用、
要求访问令牌的无界面后端，不是网页入口。

## 从旧版 CLI / 浏览器工作台迁移

- 已安装的旧 CLI 请改为安装 TT Desktop。配置、环境、技能和业务数据都在
  `%APPDATA%\tt`，安装 Desktop 后会继续读取，不需要重新录入。
- 旧 CLI 的 `tt update` 依赖发布页里的 CLI 资产；新版本只发布 Desktop 后，
  它无法再找到可替换的 CLI 包，请直接下载 Desktop 安装包。
- 浏览器工作台已移除：桌面标题栏不再有「在浏览器中打开」，`tt serve` 也不再提供
  浏览器页面或匿名 API。普通浏览器即使知道本地地址也无法打开界面或调用管理 API。
- Desktop 内置的 `tt` 命令仍可使用：调试技能、插件命令、脚本与 Agent 工作流不受影响；
  需要 CLI 后端时运行 `tt serve`（不提供页面，仅本机命令可用）或直接使用 `tt debug serve`。

---

## 升级

在 Desktop 的「帮助 → 检查更新」查看新版，或到
https://github.com/luyaogod/TT/releases 下载新的桌面安装包覆盖安装。
升级不会改动 `%APPDATA%\tt` 下的配置、环境、技能和业务数据。

Desktop 内置的 `tt` 跟着桌面版整体升级，不接受 `tt update` 自行替换；这是有意的，
否则桌面版下次启动加载到的就不是它发布的那一份。旧独立 CLI 的升级方式已停止，
请迁移到 Desktop。

---

## 初次配置

启动 TT Desktop，在「设置 → 站点管理」添加至少一个 T100 远程 Linux 环境即可开工。
无需在浏览器中打开本机地址；Desktop 会自动启动自己的私有本地后端并加载界面。

## 技能（skills）

`tt install skills` 把官方技能与登记的第三方技能装到**一个**目录。

要一次分发到多个 AI 工具，用 `tt skills deploy`：

```bash
tt skills list                  # 看技能源、五个平台的检测与已分发情况
tt skills deploy --all          # 覆盖写入全部五个平台（当前项目）
tt skills deploy --global --agent claude   # 装到用户目录，所有项目共用
tt skills deploy --agent claude --agent codex
tt skills remove --agent claude --yes
```

平台目录（相对根目录）：`.agents/skills`、`.dsh/skills`、`.workbuddy/skills`、
`.claude/skills`、`.codex/skills`。默认根是当前项目；`--global` 或设置页「全局」把根换成
用户目录（`~/.workbuddy/skills`、`~/.claude/skills` 等）。同步是**覆盖更新**，不做版本检测；清单在
`<根>/.agents/.tt-manifest.json`（项目级或用户目录各一份）。设置页「技能 → 分发」是同一份
实现的图形面。

## 插件（plugins）

TT 支持第三方插件：一个 zip 可以贡献 CLI 命名空间（`tt <namespace> …`）、常驻服务、
Desktop 内页面和 skills，并通过 Host API 复用 TT 已经配好的数据库/SSH 连接（插件拿不到
明文口令，能用哪些环境由你逐个授权）。

```bash
tt plugin install ./myplugin.zip     # 只解包注册，不执行插件代码
tt plugin enable  com.example.myplugin --allow profiles.list,db.connect --env prod
tt plugin list --all                 # 版本、启停、贡献面
tt plugin doctor                     # 清单/兼容/页面/服务/技能 自检
tt plugin logs com.example.myplugin  # 最新一次运行的日志
tt plugin update --index <发布索引> --dry-run   # 手动升级（不自动）：先看计划
tt plugin rollback com.example.myplugin         # 切回上一个版本
tt plugin disable com.example.myplugin
```

- **装插件 = 运行别人的本机程序**，TT 不做沙箱；只装可信来源。
- 升级是手动的：TT 不后台检查、不自动下载。升级失败会自动回滚到原来的版本。
- Host API 独立挂在 `/hostrpc/`（ConnectRPC v1），与设置页的连接测试是同一份实现。

作者与用户文档：[插件作者指南](.agents/docs/plugin-system/11-plugin-author-guide.md)、
[用户指南](.agents/docs/plugin-system/12-user-guide.md)、
[发布索引格式](.agents/docs/plugin-system/13-release-index.md)。

## TT SKILL HUB

如果需要贡献skill，请遵循下面的格式，将你的skill仓库连接、摘要和描述通过PR的形式推送到本文档本章节

|name&link|abstract|description|
|---|---|---|
|[bdl-tutorial](https://github.com/luyaogod/bdl-tutorial.git)|BDL语法SKILL|当不理解T100项目中的`.4gl`文件里的BDL语法规范时，请激活此技能。|

---

## Contributors ✨

Thanks goes to these wonderful people ([emoji key](https://allcontributors.org/docs/en/emoji-key)):

<!-- ALL-CONTRIBUTORS-LIST:START - Do not remove or modify this section -->
<!-- prettier-ignore-start -->
<!-- markdownlint-disable -->
<table>
  <tbody>
    <tr>
      <td align="center" valign="top" width="14.28%"><a href="https://github.com/liuwpa"><img src="https://avatars.githubusercontent.com/u/61258913?v=4?s=100" width="100px;" alt="liuwpa"/><br /><sub><b>liuwpa</b></sub></a><br /><a href="https://github.com/luyaogod/TT/commits?author=liuwpa" title="Code">💻</a> <a href="https://github.com/luyaogod/TT/commits?author=liuwpa" title="Documentation">📖</a></td>
      <td align="center" valign="top" width="14.28%"><a href="https://github.com/songyuliang1"><img src="https://avatars.githubusercontent.com/u/111861624?v=4?s=100" width="100px;" alt="songyuliang1"/><br /><sub><b>songyuliang1</b></sub></a><br /><a href="https://github.com/luyaogod/TT/issues?q=author%3Asongyuliang1" title="Bug reports">🐛</a></td>
      <td align="center" valign="top" width="14.28%"><a href="https://github.com/Rainco"><img src="https://avatars.githubusercontent.com/u/211707777?v=4?s=100" width="100px;" alt="Rainco"/><br /><sub><b>Rainco</b></sub></a><br /><a href="https://github.com/luyaogod/TT/issues?q=author%3ARainco" title="Bug reports">🐛</a></td>
    </tr>
  </tbody>
</table>

<!-- markdownlint-restore -->
<!-- prettier-ignore-end -->

<!-- ALL-CONTRIBUTORS-LIST:END -->

This project follows the [all-contributors](https://github.com/all-contributors/all-contributors) specification. Contributions of any kind welcome!
