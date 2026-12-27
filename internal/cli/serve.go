package cli

import (
	"context"
	"fmt"
	"log"
	"os"
	"path/filepath"
	"strings"
	"sync"
	"time"

	"github.com/spf13/cobra"

	"github.com/luyaogod/TT/internal/audit"
	"github.com/luyaogod/TT/internal/cli/common"
	debugcli "github.com/luyaogod/TT/internal/cli/debug"
	"github.com/luyaogod/TT/internal/config"
	"github.com/luyaogod/TT/internal/connsvc"
	"github.com/luyaogod/TT/internal/debug"
	devdataserver "github.com/luyaogod/TT/internal/devdata/server"
	dictserver "github.com/luyaogod/TT/internal/dict/server"
	"github.com/luyaogod/TT/internal/eventbus"
	"github.com/luyaogod/TT/internal/hostrpc"
	"github.com/luyaogod/TT/internal/localauth"
	"github.com/luyaogod/TT/internal/plugin"
	"github.com/luyaogod/TT/internal/web"
)

// connReloader 把「配置被改写了」翻译成「连接服务的旧会话全部作废」。
//
// 为什么直接作废而不是热替换配置：会话是**已建立**的连接，它连着的目标在配置改写前
// 就定了。环境名没变、库却换了以后，旧会话继续返回旧库的数据 —— 那正是
// "查错了地方却看起来正常"。作废之后调用方重开一个会话就落到新配置上。
type connReloader struct{ svc *connsvc.Service }

// ReloadConfig 实现 web.ConfigReloader。幂等且并发安全（connsvc 自己加锁）。
func (c connReloader) ReloadConfig() error {
	c.svc.Reload()
	return nil
}

// newServeCmd 是统一的本地后端服务。
//
// TT 只保留 TT Desktop 作为受支持的产品入口。Desktop 用私有参数启动本命令，
// 由它加载内嵌 SPA；普通命令行调用只启动供 tt debug/session 使用的无界面后端。
//
//	Desktop：`--foreground --ready-json` + TT_DESKTOP=1，挂载 /debug/ SPA，
//	         不写共享状态，令牌只经就绪 JSON 交给 Electron 主进程。
//	CLI：    不挂载 SPA；令牌写入状态文件，供内置 tt 的 debug/session 命令使用。
//
// 默认后台常驻（单实例）：把自身以 --foreground 重新拉起来后立即返回，终端不被占住；
// 前台运行（看实时日志）用 --foreground，停止用 --stop。运行状态写在与调试服务同一份
// 状态文件里（.tt-serve.json），所以 `tt debug status/start/exec` 对着哪个实例都能用。
func newServeCmd() *cobra.Command {
	var (
		listen           string
		stop             bool
		foreground       bool
		readyJSON        bool
		exitOnStdinClose bool
	)
	cmd := &cobra.Command{
		Use:   "serve",
		Short: "启动本地后端服务（供 Desktop 内部与 CLI 调试使用）",
		Long: `启动 TT 的本地后端服务。

TT Desktop 是唯一受支持的产品入口，图形界面只存在于桌面窗口中。普通命令行
调用本命令启动的是**无浏览器界面**的本机后端，供内置 tt 的 debug/session 等命令使用：

  /debug/api/*  调试面 REST 与 WebSocket
  /api/*        统一配置、字典、技能、插件与更新等管理接口

所有这些入口都要求本次启动随机生成的访问令牌；普通浏览器即使知道地址也打不开
工作台或调用 API。请通过 TT Desktop 使用图形界面，不要再尝试用浏览器访问。

端口默认取配置里的 listen（缺省 127.0.0.1:28670），被占用时自动向后顺延。

默认后台常驻（单实例）：打印实际地址后立即返回，终端可以接着敲别的命令 ——
` + "`tt debug start/exec/status`" + ` 等控制命令会自动找到它。已在运行时打印它的地址后返回。

  --foreground  前台运行，日志直出终端（Ctrl+C 停止）
  --stop        停止后台实例

桌面壳（TT Desktop）用的两个开关，都是给进程间契约用的，命令行日常不需要：

  --ready-json           就绪时向 stdout 打**一行** JSON：{"ok":true,"attached":false,
                         "url":…,"pid":…,"config":…,"authToken":…}。只供 Desktop 壳
                         启动自己的隔离实例；不再附着已有服务。
  --exit-on-stdin-close  stdin 关闭即优雅退出。壳被强杀时管道会关，服务跟着收尾，
                         不留一个隐形进程占着端口与状态文件。

同一个配置目录下通常只有一个 CLI 后端实例（--stop 与自动寻址依据同一份状态文件）。
Desktop 每次启动自己的隔离私有后端，不附着也不改写 CLI 的状态文件。`,
		Args: cobra.NoArgs,
		RunE: func(cmd *cobra.Command, args []string) error {
			// 两个桌面壳开关都只对前台运行有意义：后台模式由子进程去就绪，
			// 父进程既拿不到真实地址（端口会顺延），也不会替子进程收尾。
			if readyJSON && !foreground {
				return fmt.Errorf("--ready-json 只能与 --foreground 一起用：后台模式由子进程就绪，父进程拿到的不是真实地址")
			}
			if exitOnStdinClose && !foreground {
				return fmt.Errorf("--exit-on-stdin-close 只能与 --foreground 一起用")
			}

			path, err := common.ResolveConfig(true)
			if err != nil {
				return err
			}
			dir := filepath.Dir(path)

			if stop {
				return debugcli.StopBackground(dir)
			}

			// 首次运行落一份骨架：配置页要有文件可编辑，界面首屏也会检查
			// 数据目录里有没有建出 config.json。
			if err := config.EnsureExists(path); err != nil {
				return err
			}

			// 默认后台常驻：把自身以 --foreground 拉起来后立即返回，父进程不装配服务
			// （装配了也用不上，还要跟着子进程一起退）。
			if !foreground {
				args := []string{"serve"}
				if listen != "" {
					args = append(args, "--listen", listen)
				}
				_, err := debugcli.StartBackground(path, debugcli.ServeSpec{
					Prefix:   "TT",
					StopHint: "tt serve --stop",
					APIBase:  debugcli.APIBaseUnderDebug,
					Args:     args,
				})
				return err
			}

			// Desktop 的界面只由桌面壳启动的私有后端提供。它永远不附着到命令行
			// 已启动的服务，也不改写 .tt-serve.json：CLI 调试会话与桌面窗口互不接管。
			desktopUI := readyJSON && os.Getenv("TT_DESKTOP") == "1"

			// 允许空环境：首次运行还没有任何环境，服务要能先起来，
			// 用户再到配置页里添加。CLI 命令那条路径仍然是"没配环境就报错"。
			cfg, err := debug.LoadConfigAllowEmpty(path)
			if err != nil {
				return err
			}

			// 启动清理缓存:只删超过 CacheMaxAge 的,不动手上的东西 ——
			// spill 里那些文件的用途正是"刚才那条查询的完整结果",启动即全清会把
			// 上一条命令刚告诉用户的东西删掉(见 internal/config/cache.go)。
			// 清缓存是维护动作不是启动前提,失败只报一行,不让服务起不来。
			if removed, freed, cerr := config.CleanCache(dir, config.CacheMaxAge); cerr != nil {
				fmt.Fprintf(os.Stderr, "缓存清理未完成: %v\n", cerr)
			} else if removed > 0 {
				fmt.Printf("已清理过期缓存 %d 个文件(释放 %.1f MB)\n",
					removed, float64(freed)/(1<<20))
			}
			cfg.DataDir = dir

			token, err := localauth.NewToken()
			if err != nil {
				return fmt.Errorf("生成本地服务令牌失败: %w", err)
			}

			// 调试子系统只提供 API；Desktop 的 SPA 统一由 internal/web 从 /debug/ 提供。
			debugSrv := debug.NewServer(cfg, nil, path)

			// 库目录**不在这里注入**：dictserver 每次访问时按配置算（顶层 dict.dir，
			// 空则 <数据目录>/dict），这样设置页改完立即生效，不会"改了还写老地方"。
			// 统一层的配置状态仍用「单文件」口径；设置页已改为按环境显示库目录。
			syncDefault := config.LocationsAt(path).SyncTarget("", "")
			dictSrv := dictserver.New(path)
			// 开发资料（给 model 的原材料）。与字典侧**不同一个包、不同一个前缀**：
			// /api/devdata/* 由它独占（见 internal/web 的 routes），任务状态也在它自己
			// 的 Manager 里 —— 与 /api/mirror、/api/dbsync 的长跑任务互不干扰。
			devdataSrv := devdataserver.New(devdataserver.Options{ConfigPath: path, Version: Version})

			// ---- 连接服务与 Host API ----
			//
			// 一个 connsvc 实例同时交给：设置页的"测试连接"（进程内直接调用）、
			// Host API 的 ConnectRPC handlers（进程外插件）。这就是"同服务、双接入"：
			// 不存在第一方走一套、插件走另一套连接逻辑。
			//
			// 令牌表先只由 supervisor 签发（阶段 3 接入）；在此之前 /hostrpc/ 已挂载但
			// **没有任何有效令牌** —— 未认证请求一律 401，不会开出一个匿名可用的连接面。
			// 审计落在服务日志里（不含 SQL 文本/命令内容/秘密）。
			// ---- 插件注册表 / 管理面 / supervisor ----
			pluginStore := plugin.NewStore(config.LocationsAt(path))
			pluginMgr := plugin.NewManager(pluginStore, reservedNamespaces())
			pluginMgr.ConfigPath = path
			pluginMgr.HostAPIVersion = connsvc.HostAPIVersion

			auditLog := log.New(os.Stderr, "[connsvc] ", 0)
			auditW, aerr := audit.Open(audit.DefaultPath(path))
			if aerr != nil {
				auditLog.Printf("打开审计日志失败: %v", aerr)
			} else {
				defer auditW.Close()
			}
			connSvc := connsvc.New(connsvc.Options{
				ConfigPath: path,
				TTVersion:  Version,
				// 授权来源 = 插件注册表：每次判定现读，撤权立即生效（不需要重启）。
				Authorizer: plugin.RegistryAuthorizer{Store: pluginStore},
				Audit: func(ev connsvc.Event) {
					if auditW != nil {
						auditW.Log(ev)
					}
					if ev.OK {
						return // 成功路径不刷 stderr：一次页面点三下会淹掉真正的错误
					}
					auditLog.Printf("action=%s caller=%s env=%s kind=%s code=%s ms=%d",
						ev.Action, ev.Caller, ev.Env, ev.Kind, ev.Code, ev.DurationMS)
				},
			})
			tokenStore := hostrpc.NewTokenStore()
			events := eventbus.New(200)
			hostRPCHandler := hostrpc.NewHandler(hostrpc.Deps{
				Service: connSvc,
				Auth:    hostrpc.NewTokenAuthenticator(tokenStore),
				Events:  events,
			})
			events.Publish("plugin.reload", map[string]any{"reason": "serve.start"})

			// supervisor 的 Host API 地址要等服务真正监听后才确定（端口可能被顺延），
			// 所以先建出来、listen 之后再填 HostAPIURL 并拉起已启用的服务。
			sup := plugin.NewSupervisor(pluginStore, tokenStore, connSvc, "", Version)
			sup.Logf = func(format string, a ...any) { auditLog.Printf(format, a...) }
			pluginMgr.Hooks = servePluginHooks{sup: sup, tokens: tokenStore, conn: connSvc, logf: sup.Logf}
			// 升级/回滚要真停真起服务并撤旧实例凭证 —— 这件事只有长命的 serve 进程做得成。
			pluginMgr.Runtime = serveUpdateRuntime{sup: sup, tokens: tokenStore, conn: connSvc}

			// 插件页面资源与私有 RPC 代理（/plugins/*）。
			// Host API 桥的目标地址按请求自己的 Host 拼（回环），不需要等监听端口确定。
			pluginUI := plugin.NewWebHandler(pluginStore, sup.Endpoint)
			// 技能期望态重算与命令行共用一份实现（skills_sync.go）：设置页里点启用/停用/
			// 卸载，效果必须和 `tt plugin enable/disable/uninstall` 完全一样。
			pluginMgr.SkillsSync = syncPluginSkills

			serveSpec := debugcli.ServeSpec{
				Prefix:           "TT",
				StopHint:         "tt serve --stop",
				APIBase:          debugcli.APIBaseUnderDebug,
				AuthToken:        token,
				ReadyJSON:        readyJSON,
				ExitOnStdinClose: exitOnStdinClose,
				NoSharedState:    readyJSON,
			}
			serveStart := func(ctx context.Context, onReady func(addr string)) error {
				// 停止路径有两条（Ctrl+C 与 /api/shutdown），两条都可能先到，
				// 所以统一收口到 sync.Once —— 否则会重复 close 同一个 channel 而 panic。
				ctx, cancel := context.WithCancel(ctx)
				defer cancel()
				var once sync.Once
				stopWeb := func() { once.Do(cancel) }

				svc := web.New(web.Options{
					AuthToken:  token,
					DisableUI:  !desktopUI,
					DebugFS:    common.WebFrontend(),
					ConfigPath: path,
					Version:    versionString(),
					// 裸版本给更新机制用（与展示串分开，见 web.Options.BareVersion）：
					// 干净件下就是构建注入的那个值；本地 go build 时为空 → 只允许查到“版本号不可用”。
					BareVersion: Version,
					Debug:       debugSrv.Handler(),
					Dict:        dictSrv.Handler(),
					DevData:     devdataSrv.Handler(),
					// 设置页的"测试连接"与插件 Host API 用同一个连接服务实例。
					ConnSvc: connSvc,
					HostRPC: hostRPCHandler,
					// 插件管理（安装/启停/授权/自检）。只碰元数据与载荷，不启动插件代码。
					PluginMgr: pluginMgr,
					PluginUI:  pluginUI.Handler(),
					// 列表里附带运行态（state/addr/pid/restarts）。CLI 的 list 不带：
					// 一条 list 不该为了一行状态去碰进程表。
					PluginStatuses: sup.Statuses,
					// 配置写入后让持有内存态的子系统重新加载，否则它们内存里还是旧环境，
					// 表现是"改了没生效"。连接服务还要把旧会话全部作废 —— 旧会话连着的是
					// **旧目标**，而调用方看到的仍是同一个环境名。
					Reloaders: []web.ConfigReloader{debugSrv, connReloader{svc: connSvc}, eventReloader{bus: events}},
					Shutdown:  stopWeb,
					// 统一层配置状态仍按旧的单文件口径显示；设置页已改用 /api/dbsync 的库目录。
					SyncDefaultTarget: syncDefault,
				})

				addr := listen
				if addr == "" {
					addr = cfg.Listen
				}
				used, err := svc.ListenAndServe(addr)
				if err != nil {
					return err
				}
				// 状态文件里的地址要给客户端点，所以通配监听(0.0.0.0/[::])换成本机地址。
				shown := displayAddr(used)
				onReady(shown)

				// Host API 地址此刻才确定（端口可能被顺延）。插件服务从这里拿到它。
				sup.HostAPIURL = "http://" + shown + hostrpc.Prefix
				startEnabledServices(pluginMgr, sup, sup.Logf)

				<-ctx.Done()

				// 收尾顺序：先停插件服务（它们可能正用着连接），再关连接服务的全部会话。
				sup.StopAll()
				connSvc.CloseAll()
				return nil
			}
			err = debugcli.RunForeground(path, serveSpec, serveStart)
			return err
		},
	}
	cmd.Flags().StringVar(&listen, "listen", "", "监听地址（缺省取配置里的 listen）")
	cmd.Flags().BoolVar(&stop, "stop", false, "停止后台实例")
	cmd.Flags().BoolVar(&foreground, "foreground", false, "前台运行，日志直出终端（默认后台常驻）")
	cmd.Flags().BoolVar(&readyJSON, "ready-json", false,
		"就绪后向 stdout 打一行 JSON（桌面壳用；需与 --foreground 同用）")
	cmd.Flags().BoolVar(&exitOnStdinClose, "exit-on-stdin-close", false,
		"stdin 关闭即优雅退出（桌面壳收尾兜底；需与 --foreground 同用）")
	return cmd
}

// displayAddr 把 0.0.0.0/[::] 这类通配监听地址换成本机地址，供就绪契约和状态文件使用。
func displayAddr(addr string) string {
	host, port, err := splitHostPort(addr)
	if err != nil {
		return addr
	}
	switch host {
	case "", "0.0.0.0", "::", "[::]":
		return "127.0.0.1:" + port
	}
	return addr
}

// splitHostPort 拆 host:port。用标准库会多一个 import 且对无括号 IPv6 更严格，
// 这里的输入只来自 net.Listen 的结果，够用。
func splitHostPort(addr string) (host, port string, err error) {
	i := strings.LastIndex(addr, ":")
	if i < 0 {
		return "", "", fmt.Errorf("地址缺少端口: %s", addr)
	}
	host = strings.Trim(addr[:i], "[]")
	return host, addr[i+1:], nil
}

// eventReloader 配置保存后把 env.changed 放进事件环（插件据此刷新自己的缓存）。
type eventReloader struct{ bus *eventbus.Bus }

func (r eventReloader) ReloadConfig() error {
	r.bus.Publish("env.changed", map[string]any{"at": time.Now().Format(time.RFC3339)})
	return nil
}
