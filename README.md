# VPN233 · Wang 开发版

从正式版 v0.9.35 的源码基线重新实现。**当前是本地 TCP 代理，不是全设备 VPN，不会自动接管流量，也不能替代已安装的正式版。** 历史安装包和说明见 [v0.9.35](https://github.com/neko233-com/vpn233-client/tree/v0.9.35)。

应用和测试程序全部为 `.wang`。运行只用 Wang 内建能力和操作系统，不加载外部包、代理内核、浏览器或辅助进程。两个入口分别构建独立程序，桌面版不调用 CLI。官网部署、编译和测试工具不参与客户端运行。

## 快速开始

使用 Wang 1.1.0（Windows x64 或 Linux x86_64 musl 平台正式包）。在仓库根目录执行：

```powershell
wang task check
wang run . -- check examples/local.yaml
wang run . -- nodes examples/chain.yaml
wang run . -- route example.org examples/chain.yaml --node local-http
wang task build
wang task desktop
.\build\desktop\vpn233.exe examples/chain.yaml
```

桌面入口为 Windows x64 原生窗口。按 1/2/3 查看概览、节点、规则，停用后可选节点，首页按 Enter 启停，退出需确认。显示活动连接数与累计转发字节数。无参数启动时只允许到回环 IPv4 的连接，仍需手动启动。当前使用自绘英文字形，非 ASCII 名称以 Unicode 码位显示，选中时保留原名。

命令行程序在 `build/cli/`。例如，开两个终端运行以下命令，第二个代理经第一个代理转发，两者都只监听本机：

```powershell
wang run . -- serve examples/local.yaml
wang run . -- serve examples/chain.yaml --node local-socks
```

这两个示例只用于本地体验，不提供公网节点。客户端须显式使用 127.0.0.1:17780 或 17781；Ctrl+C 结束服务。没有节点时绝不把 PROXY 当作 DIRECT。没有身份验证，其他本机进程也能连接，请仅在可信设备上使用。

## 配置和边界

- 使用当前目录下的 UTF-8 YAML 文件（不超过 256 KiB）。只读，不导入或覆盖旧客户端的数据。只接受 `mixed-port`（省略为 7770）、`proxies` 和非空 `rules`，使用缩进列表，见 [示例](examples/chain.yaml)。不支持的字段会报错。
- 节点为无认证的 `http`（CONNECT）或 `socks5`（TCP CONNECT），需要 name/type/server/port。未指定 `--node` 时使用第一项。**这两种代理协议本身不加密流量。**
- 规则支持 DOMAIN、DOMAIN-SUFFIX、DOMAIN-KEYWORD、IP-CIDR、IP-CIDR6 和 MATCH。IP 规则只匹配请求里的字面地址，不做隐式 DNS。按顺序首次命中，动作 DIRECT / REJECT / PROXY，也可指定当前选中的节点名。无匹配拒绝。
- 直连和上游服务器拨号使用 IPv4。localhost 在本地处理；要解析其他服务器或直连域名需显式提供 `--dns <IPv4>`，只查询该服务器的 UDP/53 A 记录。PROXY 的目标域名交给上游，不在本地解析。DNS 和上游拨号有超时，但仍可能延迟其他连接。最多同时保留 127 个握手和隧道，已建立隧道空闲 120 秒关闭。
- 暂不支持远程订阅、加密节点协议、普通 HTTP 正向代理、UDP 转发、TUN、系统代理切换、托盘、签名更新及旧版完整页面。尚未验证 macOS 或 Linux 桌面。不要用开发版替换正式安装。

## WangGUI 组件库

桌面端使用三个自研的本地源码包。命令行不引入 UI。按需复制整个包目录，在消费项目的 `wang.toml` 中声明相对路径即可，不需要联网取包或启动代理。

| 包 | 功能 | 本地依赖 |
| --- | --- | --- |
| [WangGUI-Canvas](libraries/WangGUI-Canvas/README.md) | 索引色画布、裁切、圆角、文字与主题 | 无 |
| [WangGUI-Controls](libraries/WangGUI-Controls/README.md) | 按钮、导航、指标卡、状态、列表、弹窗和点击判定 | Canvas |
| [WangGUI-Window](libraries/WangGUI-Window/README.md) | 原生窗口、输入事件、逻辑坐标和缩放提交 | Canvas |

[独立计数器](examples/WidgetGallery/)不依赖客户端代码。可在仓库根目录运行：

```powershell
wang run examples/WidgetGallery       # 无头演练：点击、绘图、模态确认
wang task gallery                     # 构建 Windows x64 示例
.\build\gallery\widget-gallery.exe
```

## 验证

```powershell
wang task kiri
openspec validate --all --strict --concurrency 32
```

Kiri 使用 PowerShell 7.3+ 和预先可用的 Alpine 3.20 镜像；首次准备时获取并核验固定的 Linux Wang 工具链。执行时容器禁用外网、只读挂载源码和测试目录，不挂载真实用户配置。校验格式、类型、所有权、VM/WBC/原生测试和 Linux 原生进程间的真实回环通信，包含本地 DNS 响应、两种上游、拒绝不回落、半关闭和并发转发；交叉构建 Windows 入口和窗口测试。可用 `pwsh -File scripts/check-kiri.ps1 -SmokeOnly` 单独验证网络链路。

Windows 窗口必须另在 Windows x64 验证：

```powershell
wang build-bin tests/WindowSmoke.wang -o build/window-smoke
.\build\window-smoke\vpn233.exe
```

工作流仅验证开发版，不生成安装器、发布标签或替换正式版。迁移待办见 [OpenSpec](openspec/changes/rewrite-wang-native/tasks.md)。
