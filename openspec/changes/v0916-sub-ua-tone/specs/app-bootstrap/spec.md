## ADDED Requirements

### Requirement: 远程订阅使用内核客户端标识

拉取远程订阅时 SHALL 使用可被订阅服务识别为 mihomo 的 User-Agent，不得使用浏览器模拟标识。

#### Scenario: 订阅服务按客户端发放配置

- **WHEN** 用户新增或刷新远程订阅
- **THEN** HTTP 请求声明 mihomo 客户端，服务可返回对应 YAML
