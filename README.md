# VPN233 · Wang 开发版

从正式版 v0.9.35 的源码基线重新实现。**当前是本地 TCP 和 SOCKS5 UDP 代理，不是全设备 VPN，不会自动接管流量，也不能替代已安装的正式版。** 历史安装包和说明见 [v0.9.35](https://github.com/neko233-com/vpn233-client/tree/v0.9.35)。

应用和测试程序全部为 `.wang`。运行只用 Wang 内建能力和操作系统，不加载外部包、代理内核、浏览器或辅助进程。两个入口分别构建独立程序，桌面版不调用 CLI。官网部署、编译和测试工具不参与客户端运行。

## 快速开始

首次执行 `wang task restore` 从六个独立 Release 下载固定版本源码 ZIP。SHA-256、版本及传递依赖全部匹配后才会安装到忽略版本控制的 `.packages/ui/`。后续用本地缓存离线恢复；也可以通过 `pwsh -File scripts/restore-frameworks.ps1 -Offline -ArchiveDirectory <源码ZIP目录>` 指定归档目录。框架版本与客户端版本互不联动。

只面向 **Windows x64** 和 **macOS arm64（Apple Silicon）**。安装相应平台的 Wang 1.1.0 正式包和 PowerShell 7.3+。在仓库根目录执行：

```powershell
wang task restore
wang task check
wang run . -- check examples/local.yaml
wang run . -- nodes examples/chain.yaml
wang run . -- groups examples/groups.yaml
wang run . -- explain example.org examples/groups.yaml --select Regional East
wang run . -- route example.org examples/chain.yaml --node local-http
wang task build
wang task desktop          # Windows x64 GUI 和 ZIP
wang task macos            # macOS arm64 .app、ZIP 和 CLI
```

## 桌面预览包

两个目标均生成桌面 ZIP 和同名 `.zip.sha256`。不要分发整个编译目录。客户端 ZIP 不含测试数据、配置、命令行工具或编译中间文件，也不改变独立框架只发源码 ZIP 的约定。

| 命令 | 产物 | 内容 |
| --- | --- | --- |
| `wang task desktop` | `build/windows-x64/VPN233-windows-x64.zip` | `VPN233/vpn233.exe` 和字体许可。使用 Windows x64 GUI 子系统，正常启动不弹控制台。 |
| `wang task macos` | `build/macos-arm64/VPN233-macos-arm64.zip` | Apple Silicon 的 `VPN233.app`，含图标、版本信息及字体许可。macOS 本机构建另做临时签名，交叉构建不等同于签名包。 |

Windows 本地运行示例：`.\build\desktop\vpn233.exe examples/chain.yaml`。在 Mac 上可从可写工作目录运行 `/path/to/VPN233.app/Contents/MacOS/vpn233`。请使用可信的独立可写工作目录保存工作区和显示偏好。预览包不含安装器，未做开发者签名或公证，不能替换已安装正式版。

- 桌面应用支持 `--version` 和 `--check-window`。后者打开非激活窗口，提交首页与节点页两帧，核对原生窗口修订号后关闭。它不会读取配置、监听网络或写偏好。Windows 图形程序请通过启动器重定向输出并等候退出码，普通命令行入口仍在 `build/cli/`。
- `wang task native` 对主机对应的 ZIP 校验 SHA-256、包内路径、权限和逐文件内容，再实际运行解压后的桌面程序，并与 `wang.toml`、CLI 版本核对。额外或重复条目、校验和错误、内容篡改、目标目录已存在都应拒绝。校验和不是发布者身份证明。
- 打包和验收只用本地构建输出。不会将预览包发布为 Release，也不会执行覆盖安装、修改代理设置或导入旧版数据。

桌面沿用旧版 VPN233 的中文布局，参考 Clash Verge Rev。按 1–9 查看首页、节点、规则、连接、流量、日志、订阅、DNS 和设置，按 0 进入地图。首次打开不创建演示配置也不监听。首页 Enter 进入订阅或启停本地代理。停止、重启和退出均需再次确认。点击活跃连接进入连接页，点击其他统计卡进入流量页。顶部和首页的模式切换共用确认和生效逻辑。

普通构建不需要安装字体。界面内嵌 Noto Sans SC 的抗锯齿字形子集，随程序附上 [SIL OFL 许可](resources/NotoSansSC-OFL.txt)。修改中文文案后，在有匹配字体版本的 Windows 上运行 `pwsh -File scripts/bake-font.ps1` 更新字形。可用 `wang run tests/Preview.wang -- build/home.png 1` 渲染空首页，或将末尾参数换成 `2 --fixture` 查看测试节点。请指定未占用的文件名。

普通命令行程序在 `build/cli/`。例如，开两个终端运行以下命令，第二个代理经第一个代理转发，两者都只监听本机：

```powershell
wang run . -- serve examples/local.yaml
wang run . -- serve examples/chain.yaml --node local-socks
```

这两个示例只用于本地体验，不提供公网节点。客户端须显式使用 127.0.0.1:17780 或 17781；Ctrl+C 结束服务。没有节点时绝不把 PROXY 当作 DIRECT。没有身份验证，其他本机进程也能连接，请仅在可信设备上使用。

## 桌面外观和日志级别

- 在 **设置 → 客户端 → 外观** 选择浅色或深色，十一个页面即时换色，无需点「保存并应用」。布局、导航及现有连接不变。默认浅色，手动选择，不自动跟随系统。
- 在 **日志** 页面底部选择记录级别。静默停止新增日志；错误保留失败事件；警告还包含拒绝事件；信息为默认；调试额外记录命中规则的序号和协议。代理运行中可直接切换，界面会等待后台确认。调整级别不删除已有记录，也不停止连接计量。顶部类别和文字筛选只改变显示。
- 这两项偏好只在选择后异步写入当前工作目录的 `vpn233.display.local.json`，不含日志或连接信息，也不改 `vpn233.local.json` 的格式。文件损坏、不可写或检测到外部改动时只在本次会话生效。不要让多个实例共用同一工作目录。
- 离线预览深色设置页：`wang run tests/Preview.wang -- build/dark-settings.png 9 --dark`。加 `--fixture` 可查看测试数据，预览不会读写偏好。
- 预览新建节点：`wang run tests/Preview.wang -- build/nodeform-day.png 7 --node-form`。改用 `--picker --dark` 可查看深色文件选择页，文件名为预览样例。

## 进程与代理控制

- 侧栏「进程」显示 VPN233 客户端和内置代理。两者共用一个进程，不启动外部内核。启动时间按 UTC 显示，运行时长按单调时钟计算。Wang 1.1.0 未提供可在两个目标上使用的自身 PID 和内存读数，页面不展示估算值。
- 「启动代理」使用当前配置。启动中不显示上一次监听的地址或连接数；收到后台首次快照后，才显示实际监听端口和活跃连接。启动失败可检查端口占用或配置后重试。
- 「停止代理」断开已有连接，保留客户端窗口。「重启代理」先结束旧任务，再用已确认的内存配置和日志级别重新监听，不重新读取 YAML；若要应用磁盘上的修改，请在订阅页重新载入。配置正在应用时，不能停止或重启。确认框可按 Esc 取消。
- 可在设置中将「进程」选为启动页，候选顺序与侧栏一致，打开时不会自动启动代理。离线预览：`wang run tests/Preview.wang -- build/process-day.png 11 --fixture`。追加 `--restart` 预览重启确认框，预览不启动监听。

## 桌面工作区

从首页点 **添加订阅**，或按 7 进入「订阅」。无需迁移旧版数据，首次打开不会扫描旧版目录或启动代理。

- **已有配置**：把文件放在工作目录下的 `vpn233-profiles/`，点「浏览」或「选择文件」。可搜索名称或相对路径，↑ ↓ 选中，Enter 确认导入，F5 刷新，Esc 取消。列出文件时不读取配置正文。仅显示非空、至多 256 KiB 的普通 YAML / YML，排除点开头的路径和符号链接。目录遍历结果超过 1024 项、候选超过 256 个或清单超过 64 KiB 时，请缩小目录或直接输入相对路径（如 `profiles/home.yaml`）后按 Enter。
- **只有节点信息**：点「新建节点」，填名称、IPv4 或域名、端口，选择 HTTP 或 SOCKS5；仅在 SOCKS5 上游支持时开启 UDP。表单不支持账号密码，这两种协议本身不加密传输，请只在可信网络中使用。使用上游域名时需配置 DNS。
- **新建并使用**：校验通过后，在 `vpn233-profiles/<节点名称>.yaml` 原子新建单节点配置，不覆盖同名文件。默认规则为 `MATCH,PROXY`，不会改变现有模式（直连模式仍绕过节点）。若写入成功但运行中的代理拒绝切换，原配置继续工作，新文件保留，可稍后再导入。
- 支持最多 64 个本地 YAML 引用。选卡片切换，「载入当前」重读文件，「移除」二次确认后只忘记引用，原件不动。移除活动配置前需要停止代理。
- 节点和规则页可搜索。点击节点页左侧的手动策略组，再点成员切换。默认节点和其他组独立记忆选择；某条规则固定指定节点时不会被默认选择替换。运行中切换节点、配置、监听端口或解析器时，由网络线程确认成功后再更新界面。新请求使用新配置，已有隧道保持原来的出口。校验失败或新端口占用时继续使用旧配置。
- DNS 只支持显式 IPv4 解析器和本地转发器。设置页支持端口覆盖、启动页和 Rule / Global / Direct 模式。**Global 和 Direct 会忽略全部规则，包括 REJECT**，切换前需确认。Global 必须有节点。
- 工作区在 Wang 文件沙箱根目录的 `vpn233.local.json` 中保存相对路径、每个配置的选中节点、DNS、端口、模式和启动页。请使用可写且可信的私有工作目录，避免多个实例共用。仅载入格式版本 2 的 Wang 工作区。其他版本不会恢复订阅或设置，也不会转换或覆盖文件；此时手动导入仅在本次会话生效。损坏、不可写或被修改的工作区不会用默认值主动覆盖；保存失败时界面标明只在本次会话生效。启动时不会自动接管网络。
- Tab 聚焦输入，方向键、Home / End、退格和 Delete 编辑，Esc 撤销编辑，PgUp / PgDn 翻页。未收录的字符显示为方框，不改变原文件名或节点名。

## 地图与节点测试

- 地图使用离线海岸线（源自本项目原有的 Natural Earth 110m 公共领域数据）和 79 个地点、370 条别名。地区由**节点名称**推断，并非真实 IP、GPS 或 GeoIP 定位。未识别的节点只计入未知数。地图不加载在线瓦片，不自动联网。
- 向左右拖动地球或使用左右方向键旋转；双击、Home 或「重置视角」复位。右侧列表可按当前选择、延迟、名称或节点数排序，支持 PgUp / PgDn。第一次选地区仅预览，手动组第二次选相同地区才申请切换至其中实测最快的节点。轮询组只预览。无成功测量时不会盲选。
- 节点与地图共享策略组选择。地图只显示当前组直接包含的具体节点；嵌套组、DIRECT、REJECT 不是地理节点。切换仍由运行中的代理确认，已打开的连接不受影响。
- **手动测速会联网**。点节点卡片右上角的闪电按钮，只测试这个节点，不切换出口。轮询组也能逐个测速。点「测试本组」仅测当前组直接包含的节点，不展开嵌套组，不测试 DIRECT / REJECT。输入搜索词后按钮改为「测试筛选」，包含所有页的匹配节点。「测试全部」始终指整份配置，不受组和搜索限制。
- 点击时确定名单，测试中切换策略组、翻页或更改筛选不改变本次范围。只清除这批节点的旧延迟。最多并行 4 项，点「取消测试」或在搜索框未聚焦时按 Esc，停止派发并关闭本批等待中的 DNS、拨号和握手，保留已经完成的结果。结果仅驻留内存，配置来源、解析器或监听端口变化时清空。
- 每个 HTTP / SOCKS5 节点只请求到固定 `www.gstatic.com:443` 的代理隧道；时间包含解析节点服务器、连接和代理协商，不含目标 TLS 握手和 HTTP 请求，不代表网站可用或下载速度。低于 150 ms 为绿色，150–349 ms 为黄色，350 ms 及以上为红色，失败显示「失败」。
- 节点页底部可选默认、延迟、名称或地区排序，也可在搜索框未聚焦时用左右键切换。先对全部匹配成员排序，再分页；地区按名称推断的地区代码排列，无法识别的排在最后。排序不改变配置或轮询次序。
- 离线预览：`wang run tests/Preview.wang -- build/node-timing.png 2 --timed --dark`。改成页码 10 可预览地图。示例延迟只用于预览，不启动测速任务。

## 连接建立与取消

网关在同一个网络线程分步推进 DNS、TCP 拨号和 HTTP CONNECT / SOCKS5 协商。等待某个上游时仍可收发其他隧道的数据、处理新请求和应用配置。只在上游就绪后才向客户端确认连接，代理协商不会读掉隧道首字节。下载工具独立运行，节点测速在单独的后台任务中分步推进，两者均不阻塞代理事件循环。

- TCP 建连阶段最多 5 秒，普通代理握手另限 5 秒；加密 CLI 的 TLS 验证与 CONNECT 共用 8 秒。整条出站建立流程另有 15 秒上限。127 个总名额包括尚未完成的入站请求、正在拨号的请求、已建立隧道和 UDP 关联。
- UDP 每个关联只保留一个等待解析或协商的数据报，后续数据报留在系统队列。已有回包可以继续转发。超过系统队列容量可能丢包。
- 新配置验证成功后，已经选择旧路由但尚未连通的请求会被取消，不会自动改投新出口；已连通的 TCP 隧道保留。配置被拒绝时，不中断原有建连过程。停止监听会同步释放待处理的连接，不需要等待对端回复。

## DNS 主备和缓存

在 DNS 页按优先级输入 1 至 3 个不同的 IPv4 地址，使用英文逗号分隔，不加空格。点击「保存并应用」后，页面列出实际生效的顺序。留空关闭本地查询；已填写的 IP 和 localhost 无需网络解析。命令行示例（仅校验，不启动代理）：

```powershell
wang run . -- check examples/local.yaml --dns "127.0.0.1:1053,127.0.0.1:2053"
```

- 只查询用户指定的解析器。默认端口为 53，仅 `127.0.0.1` 可指定其他端口；拒绝重复、首段为零及多播或保留高段地址。外部 DNS 属于明文传输，备用服务器可能看到同一查询。不要填写不信任的地址。
- 直连域名和节点服务器使用 A 记录。先请求 UDP，只有来源、事务 ID、问题都匹配的截断应答才会向同一端点重试 TCP。只在超时、网络失败或 SERVFAIL 后顺序切换。不存在的域名、没有 A 记录、拒绝及畸形应答不会触发下一台解析器。全部尝试共享 1 秒预算，不回退到系统 DNS。
- 每个代理实例最多在内存缓存 128 条成功结果。有效期取命中的 CNAME 链和 A 记录集最短 TTL，最长 300 秒。TTL 为零或最高位为 1 时不缓存。配置成功切换、订阅刷新或停止代理后清空；未通过校验的配置不影响已有缓存。节点手动测试和单次下载不共享代理缓存。
- 经过代理的目标主机名仍交给上游；拒绝的请求不发起目标解析。

## 轮询负载均衡

[pool.yaml](examples/pool.yaml) 展示了手动组 Browsing 如何选择 Pool。Pool 的 `type: load-balance` 和 `strategy: round-robin` 都要显式填写。该功能参考 [Mihomo 负载均衡](https://wiki.metacubex.one/config/proxy-groups/load-balance/) 的轮询策略，只处理静态节点列表，不接受其他策略、外部提供者、健康检查 URL 或自动测速参数。

- 每次新 TCP 连接尝试按声明顺序选下一个成员。多个规则或嵌套手动组指向同一轮询组时共享进度。失败占用一次轮次，不将这次请求改发到其他节点或直连。已有隧道不因轮询而更换出口。
- UDP 只在显式支持 UDP 的 SOCKS5 成员间独立轮询。同一关联访问同一组的不同目标时固定出口，下一关联才轮到下一个成员。没有合格成员时拒绝，不回退。
- 轮询组只能包含具体节点，不能包含其他组、内置动作、未知或重复成员。可以在手动组选择轮询组，不能指定轮询组内某个节点。切换和重载前会检查所有启用成员的地址、监听冲突和传输支持。成功应用配置后重新开始轮询，原 UDP 出口重新绑定；失败保留现有配置及轮次。轮次不写入工作区。
- 节点页仍可过滤、排序和测速，地图可旋转及预览地区。这些操作不改变轮询顺序。连接详情显示实际出口；`groups` 标注 `[round-robin]`，`explain` 显示 TCP/UDP 候选数，不预占轮次。

```powershell
wang run . -- groups examples/pool.yaml
wang run . -- explain example.org examples/pool.yaml --network udp
wang run . -- route example.org examples/pool.yaml --select Browsing REJECT
wang run tests/Preview.wang -- build/pool.png 2 --pool
```

## SOCKS5 UDP

客户端向同一混合监听端口发起 [UDP ASSOCIATE](https://www.rfc-editor.org/rfc/rfc1928.html#section-7)，再向返回的回环 UDP 端口发送带 SOCKS5 地址头的数据报。保持 TCP 控制连接打开。只接受来自 127.0.0.1 的请求；如果没有指定 UDP 源端口，第一个格式正确的未分片报文会锁定端口。

- 每个数据报按目标独立匹配规则、策略组或当前模式。DIRECT 支持 IPv4 和经显式解析器解析的域名，REJECT 丢弃。UDP 上游只支持显式设置 `udp: true` 的 SOCKS5 节点（见 [chain.yaml](examples/chain.yaml)），须由上游支持 UDP 中继。客户端保持原目标地址头，由上游处理域名和 IPv6 目标。上游中继地址只接受与控制端相同的 IPv4，或使用 0.0.0.0 指示控制端 IP。HTTP 节点、未启用 UDP、协商失败、无匹配及分片报文均不会回退直连。
- 每个关联拥有独立客户端端口、直连出口和最多 4 个上游中继。直连仅接收最近 120 秒联系过的至多 64 个地址与端口的回复。最多 16 个关联，计入 127 个总连接限制。有效 SOCKS5 UDP 帧不超过 65507 字节（含地址头），不支持分片重组。
- 连接页按关联展示，统计成功发送的有效负载，不计 SOCKS5 头。多个目标共用同一关联时不把总流量归给最后一个目标。TCP 控制连接关闭、手动断开或空闲 120 秒会释放关联。切换节点、模式或配置成功后丢弃旧出口及回复许可，下一包使用新规则。UDP 代理不等于 TUN 或系统代理。

## 规则与命中查询

桌面规则页支持「默认、类型、策略、域名」四种排序，左右键切换。点击规则查看完整订阅原文，Esc 或 Enter 返回。排序和过滤只影响显示，行号和生效顺序始终以订阅为准。

- `NETWORK` 区分 TCP 与 UDP。`IN-TYPE` 区分 HTTP（含 CONNECT）与 SOCKS（含 UDP），也可以写 `HTTP/SOCKS`。
- `DST-PORT`、`SRC-PORT` 和 `IN-PORT` 分别使用请求目标端口、本地客户端源端口和实际接收该连接的监听端口。UDP 使用已绑定的客户端数据报源端口和控制连接的混合监听端口。端口范围写为 `80/443/8000-8090`，也可用逗号分隔；1–65535，最多 64 段，不接受前导零和逆序区间。
- `DOMAIN-WILDCARD` 匹配完整域名，`*` 表示零个或多个字符（可跨点），`?` 表示一个字符。不对 IP 字面量执行域名通配符匹配。
- `AND` 和 `OR` 至少需要两个子条件；`NOT` 只能有一个。允许最多 8 层逻辑、每条总计 64 个条件和运算符。原始规则不超过 640 字符，策略名替换为内部动作后不超过 512 字符。每个候选配置生效前会校验所有分支，未命中一律拒绝。
- 语法参考 [Mihomo 路由规则](https://wiki.metacubex.one/config/rules/)和[端口范围](https://wiki.metacubex.one/handbook/syntax/)。这是受限子集：匹配到不支持 UDP 的上游时直接拒绝，不继续尝试后面的直连规则。

使用 [transport.yaml](examples/transport.yaml) 离线查询，不会启动监听或产生目标流量。下面两个请求使用相同主机和端口，TCP 经 Relay，UDP 被拒绝。

```powershell
wang run . -- explain example.org examples/transport.yaml --network tcp --in-type http --port 443
wang run . -- explain example.org examples/transport.yaml --network udp --in-type socks --port 443
wang run . -- route example.org examples/transport.yaml --network udp --in-type socks --port 53 --src-port 51823
```

`route` 只输出动作，`explain` 另显示命中的原始规则及所选节点或轮询组信息。只需提供判定所必需的参数，监听端口来自配置。如果缺少信息导致无法判断首条命中，命令退出码为 2；不会假设协议、端口或跳到下一条。

## 配置和边界

- 使用当前目录下的 UTF-8 YAML 文件（不超过 256 KiB）。只读，不导入或覆盖旧客户端的数据。支持 `mixed-port`（省略为 7770）、`proxies`、`proxy-groups` 和非空 `rules`，可用缩进列表或单行内联映射和列表，见 [示例](examples/groups.yaml)。不支持的字段会报错。
- 节点为无认证的 `http`（CONNECT）或 `socks5`（TCP CONNECT、可选 UDP ASSOCIATE），需要 name/type/server/port。未指定 `--node` 时使用第一项。**这两种代理协议本身不加密流量。**
- 除上述条件外，规则还支持 DOMAIN、DOMAIN-SUFFIX、DOMAIN-KEYWORD、IP-CIDR、IP-CIDR6 和 MATCH。IP 规则只匹配请求里的字面地址，不做隐式 DNS。按顺序首次命中，动作 DIRECT / REJECT / PROXY，也可指定任意已声明节点或选择组。无匹配拒绝。
- 直连和上游服务器拨号使用 IPv4。localhost 在本地处理；解析其他节点服务器或直连域名需显式设置 DNS，详见上文。已建立隧道空闲 120 秒关闭。
- `proxy-groups` 最多支持 64 个组（手动与轮询合计）。`type: select` 手动组可嵌套、前向引用，默认选择第一项。循环、空组、未知成员、重复名称或不支持的策略会拒绝整个候选配置。可重复指定 `--select 组名 成员`；`--node` 设置默认节点。组名为 `PROXY` 时该组接管规则中的同名目标。Global 模式使用默认节点。
- 同一回环端口支持 HTTP CONNECT、SOCKS5 TCP、UDP ASSOCIATE 以及普通 `http://` 绝对地址请求。普通请求只转发一笔交易，支持 Content-Length 和 chunked 流式请求体；要求 Host 一致，不转发逐跳字段、代理认证或后续流水线请求。不支持协议升级、非空分块尾字段和持久连接。普通 HTTP 不提供端到端加密。
- 暂不支持全设备 TUN、系统代理接管、托盘、自动更新及旧版全部页面。不要用开发版替换正式安装。

## HTTPS 订阅和上游

TLS 使用 Wang 内建 `Net.Tls*`。HTTP 生态库是 [wang-http](https://github.com/neko233-com/wang-http)。本客户端的 [TLS 流适配](src/transport/Tls.md) 与 [HTTP/1.1 分帧适配](src/transport/Http1.md) 仅为兼容当前原生运行时而保留，不是额外发布的网络包。只接受显式信任的单个 DER 根证书和匹配的服务端身份，要求 TLS 1.3 + HTTP/1.1，不跟随重定向，也不回退明文。请通过可信渠道取得根证书，不要把远端 YAML 中的字段用作本地信任配置。

**独立下载工具**：`wang task fetch` 在 `build/fetch/` 下生成当前平台程序。在私有工作目录中准备一个只含一行 HTTPS 订阅地址的 UTF-8 描述文件，例如 `home.source`。参数依次为描述文件、信任根、服务器 IPv4 和新文件名（均不含 URL）。目标 IP 仅用于拨号，仍按原始主机名验证证书。

```powershell
# 将示例 IP 替换为订阅服务器的实际地址。不要把 URL 或访问凭证放到命令行。
.\build\fetch\vpn233.exe home.source root.der 192.0.2.10 downloaded.yaml
.\build\cli\vpn233.exe check downloaded.yaml
```

下载工具只做传输和 HTTP/UTF-8 校验，原子新建文件、拒绝覆盖，不自动加载或执行。须另做配置校验。订阅可能含敏感信息，只应写入受限目录，不要提交或分享。**桌面版和普通 CLI 只加载本地 YAML，不支持 HTTPS 节点。** 当前 Wang 1.1.0 无法把 CPU 窗口和 TLS 合并到同一 Windows 程序，遇到该配置会报错而非转直连。

**macOS arm64 加密版 CLI**：`wang task macos` 另生成 `build/macos-arm64/cli/vpn233`，可用 `check home.source --subscription --ca root.der --dns <SERVERS>` 在内存中验证订阅并查看响应提供的配额；`serve` 使用同样参数。支持 `type: https` 或 `type: http` 加 `tls: true` 以及可选 `sni`。不接受跳过证书验证。加密版 CLI 的描述文件可选第二行 `refresh=6h`、`12h`、`24h`、`3d` 或 `7d`（均使用 `refresh=` 前缀），不填则不自动刷新。间隔从上次请求完成时计算。更新在后台运行，不变更监听端口；下载失败、失去选中节点、非法策略组或端口变化时保留旧配置。刷新只更新内存，不写回订阅文件，不由桌面进程调用。

## 会话监控

- 连接页按目标、协议、规则和路由筛选。点击行看上下行字节、采样速率和时间；确认后按稳定 ID 关闭单条，也可确认关闭所有已建立的隧道和 UDP 关联（包括过滤后未显示的连接）。不会关掉监听器。暂不提供操作系统进程归属。
- 最近 300 条关闭记录和 800 条诊断日志只保存在内存，停止代理后仍可查看，下一次成功启动时重置。日志提供搜索、详情和清空；不记录转发内容。点击过滤框输入，Enter 失焦，Esc 清空；PgUp / PgDn 翻页。

## 流量排行和实时流量

- 按 5 进入流量页。左栏按实际出口（直连，或节点协议和名称）累计，右栏按目标主机累计，不按端口拆分。两栏分别展示相同流量，不能相加。切换「总量 / 下载 / 上传」或按左右键改变排序。百分比是所选方向占总量的比例，横条以第一名为基准。每栏每页 8 项，可单独翻页或用 PgUp / PgDn 同时翻页。
- 只统计成功转发的字节，轮询组按实际选中的节点记账。UDP 只统计有效负载：上传按请求主机，回包按真实来源或上游报告的地址。因此同一请求的域名和回复 IP 可能分列两行，不做额外 DNS 查询。这里的出口不是操作系统进程归属。
- 排行独立于最近 300 条已关闭记录，不随历史淘汰或清空而减少。只在内存中保留，每个维度最多 512 个具名项，超限或无法归属的字节计入「其他」。停止代理保留最终排行，下次成功启动时重新统计。
- 「清空统计」需要确认，从最后收到的快照起重新累计并重置曲线。不会断开连接，也不清空首页的本次运行累计、连接详情、历史和日志。点击「实时流量」查看最近两分钟内最多 120 个采样点，速率根据实际增量和时间间隔计算。停止后实时曲线和速率清零。按 Esc 返回排行。
- 离线预览：`wang run tests/Preview.wang -- build/ranking.png 5 --fixture` 或 `wang run tests/Preview.wang -- build/plot.png 5 --chart --dark`。示例只用于预览，不会进入客户端。

## WangGUI：一种风格一个框架

参考 [Awesome MyGo UI 目录](https://awesomemygo.dev/ui) 的组件库组织方式。这里的框架使用独立 Wang 源码，不加载 MyGo、Go 或第三方界面库。VPN233 只使用 WangGUI-Mono，复古框架仅供独立示例使用。命令行版不引入任何 UI 包。

| 风格框架 | 独立绘制 | 使用方式 |
| --- | --- | --- |
| [WangGUI-Mono](https://github.com/neko233-com/WangGUI-Mono/releases/tag/v0.1.0) | 圆角卡片、蓝色选中边、主次按钮 | `wang task desktop` → `build/desktop/vpn233.exe` |
| [WangGUI-Retro](https://github.com/neko233-com/WangGUI-Retro/releases/tag/v0.1.0) | 双层浮雕边、内凹仪表、方形状态灯、条纹页头 | `wang run examples/WidgetGallery/Retro`（非客户端） |

共用底层包：[Canvas](https://github.com/neko233-com/WangGUI-Canvas/releases/tag/v0.1.0) 画布和字形、[Controls](https://github.com/neko233-com/WangGUI-Controls/releases/tag/v0.2.0) 命中与输入、[Window](https://github.com/neko233-com/WangGUI-Window/releases/tag/v0.1.0) 原生事件和提交、[Charts](https://github.com/neko233-com/WangGUI-Charts/releases/tag/v0.1.0) 速率采样与曲线。每个框架在自己的仓库开发、测试、打标签，只发布源码 ZIP。本仓库只消费 [frameworks.lock.json](frameworks.lock.json) 固定的版本。原 Controls 0.1 的绘图 API 已迁移至 Mono。

[独立计数器](examples/WidgetGallery/)与 VPN233 使用相同风格接口，不引用网络或客户端模块。可在仓库根目录运行：

```powershell
wang run examples/WidgetGallery       # Mono 无头交互测试
wang run examples/WidgetGallery/Retro # Retro 运行同一段代码
wang task gallery                     # 构建 Windows x64 示例
.\build\gallery\widget-gallery.exe
```

## 验证

```powershell
wang task native
openspec validate --all --strict --concurrency 32
```

在 Windows x64 或 macOS arm64 主机上直接运行原生门禁，不依赖容器。包括格式、类型、所有权、VM/WBC/原生测试、首页空态与已载入帧差异、浅色和深色各十一页窗口、进程页确认与同端口重启、地图交互、实时日志级别和偏好写入验证和风格依赖隔离检查。代理测试在独立临时目录使用随机回环端口；HTTPS 测试只用一次性本地证书，覆盖错误根、名称不符、302、截断和二进制回显，不安装根证书，不改系统网络设置。

CI 只配置 Windows x64 和 macOS arm64 两个原生任务，不发布。跨编译生成的 ZIP 会检查 Mach-O 架构、AppKit、应用元数据、资源和可执行权限；macOS 本机打包另做临时签名校验。无开发者签名和公证。迁移待办见 [OpenSpec](openspec/changes/rewrite-wang-native/tasks.md)。
