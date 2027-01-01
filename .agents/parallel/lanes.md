# Wang 并行开发

每条 lane 单独使用分支和 worktree。仅修改自己拥有的文件，跨模块接口改动先与 owner 协调。32 为并发上限。

| ID | 模块 | 可写路径 |
| --- | --- | --- |
| L00 | integration | * |
| L01 | desktop | src/Desktop.wang、src/SessionViews.wang |
| L02 | WangGUI-Canvas | libraries/WangGUI-Canvas/ |
| L03 | WangGUI-Controls | libraries/WangGUI-Controls/ |
| L04 | WangGUI-Window | libraries/WangGUI-Window/ |
| L05 | WangGUI-Mono | libraries/WangGUI-Mono/ |
| L06 | WangGUI-Retro | libraries/WangGUI-Retro/ |
| L07 | rules | src/Rules.wang |
| L08 | WangGUI-Charts | libraries/WangGUI-Charts/ |
| L09 | WangNet-HTTP | libraries/WangNet-HTTP/ |
| L10 | WangNet-TLS | libraries/WangNet-TLS/ |
| L11 | HTTPS | src/Https.wang、src/Subscription.wang、src/Fetch.wang、src/SecureMain.wang |
| L12 | window | src/Window.wang |
| L14 | gateway | src/Gateway.wang、src/Worker.wang、src/Monitor.wang |
| L15 | protocol | src/Protocol.wang |
| L16 | dns | src/Dns.wang |
| L17 | profile | src/Profile.wang |
| L18 | input | src/Input.wang |
| L19 | upstream | src/Upstream.wang |
| L20 | cli | src/Main.wang |
| L21 | build | Taskfile.yml、wang.toml、wang.tasks.toml、scripts/、editions/ |
| L22 | ci | .github/workflows/ |
| L23 | openspec | openspec/ |
| L24 | design | DESIGN.md、docs/design/ |
| L25 | site | docs/index.html、docs/assets/、docs/CNAME |
| L26 | readme | README.md、CHANGELOG.md |
| L27 | relay | src/Relay.wang |
| L28 | test | src/Client.test.wang、tests/、examples/ |

先合入协议、规则和配置，再合入网关、入口、视图与测试。L00 只负责集成、冲突解决和桌面原生门禁。
