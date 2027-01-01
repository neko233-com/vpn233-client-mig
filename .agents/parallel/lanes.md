# Wang 并行开发

每条 lane 单独使用分支和 worktree。仅修改自己拥有的文件，跨模块接口改动先与 owner 协调。32 为并发上限。

| ID | 模块 | 可写路径 |
| --- | --- | --- |
| L00 | integration | * |
| L01 | desktop | src/Desktop.wang、src/ProcessView.wang、src/Dashboard.wang、src/Appearance.wang、src/Typography.wang、src/FontData.wang、src/Icons.wang、src/SessionViews.wang、src/TrafficView.wang、src/WorkspaceView.wang、src/ProfilePicker.wang、src/NodeForm.wang、src/RuleList.wang |
| L02 | offline geography | src/Geo.wang、src/Coast.wang |
| L03 | map | src/Globe.wang、src/Atlas.wang |
| L04 | node timing | src/Latency.wang、src/DelayBoard.wang |
| L07 | rules | src/Rules.wang、src/RuleFields.wang |
| L11 | HTTPS | src/Https.wang、src/Subscription.wang、src/Fetch.wang、src/SecureMain.wang、src/Refresh.wang、src/RefreshWorker.wang、src/transport/ |
| L12 | window | src/Window.wang、src/DesktopRun.wang |
| L14 | gateway | src/Gateway.wang、src/Opening.wang、src/Rotation.wang、src/Udp.wang、src/Worker.wang、src/Monitor.wang、src/TrafficLedger.wang |
| L15 | protocol | src/Protocol.wang、src/Datagram.wang、src/RequestBody.wang |
| L16 | dns | src/Dns.wang、src/DnsWire.wang、src/DnsTransport.wang |
| L17 | profile | src/Profile.wang、src/FlowYaml.wang、src/Policy.wang |
| L18 | input | src/Input.wang、src/Workspace.wang、src/Catalog.wang、src/ProfileFiles.wang、src/NodeDraft.wang、src/ViewPreferences.wang |
| L19 | upstream | src/Upstream.wang |
| L20 | cli | src/Main.wang |
| L21 | build | Taskfile.yml、src/Version.wang、wang.toml、wang.tasks.toml、frameworks.lock.json、scripts/、resources/NotoSansSC-OFL.txt |
| L22 | ci | .github/workflows/ |
| L23 | openspec | openspec/ |
| L24 | design | DESIGN.md、docs/design/ |
| L25 | site | docs/index.html、docs/assets/、docs/CNAME |
| L26 | readme | README.md、CHANGELOG.md |
| L27 | relay | src/Relay.wang |
| L28 | test | src/Client.test.wang、tests/、examples/ |

先合入协议、规则和配置，再合入网关、入口、视图与测试。L00 只负责集成、冲突解决和桌面原生门禁。
