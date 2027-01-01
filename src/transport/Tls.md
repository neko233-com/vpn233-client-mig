# Wang 内建 TLS 的流适配

这里不是独立发行的 TLS 库。证书校验和 TLS 记录处理使用 Wang 1.1.0 内建 `Net.Tls*`；应用只连接 TCP 与记录接口、管理短读短写和超时。内置 `TlsRaw` 是无 ALPN 的另一种传输，不能直接代替这里要求 HTTP/1.1 ALPN 的配置。

原生程序应在入口处用显式、独立提供的 DER 信任根调用 `Net.TlsClientConfig(ca)`。只有正数句柄可用；这不是系统证书库。不要从远端配置取得信任根、文件路径或验证开关。拨号 IP 和预期主机名是两个不同的输入：解析 DNS 后仍以原始 HTTPS 目标名校验证书。下例的 `fd` 是已连接套接字，`trust` 是上述配置句柄：

```wang
import "transport/Tls.wang" as Tls;

fn exchange(fd: int64, trust: int64, name: string, request: bytes) -> bool {
    const deadline = Tls.NowMs() + 8000;
    const s = Tls.Open(fd, name, trust, deadline);
    if (!s.ok) { return false; }
    const response = Bytes.New(16384);
    const ok = s.WriteAll(request, deadline) && s.ReadSome(response, 0, response.Len(), deadline) > 0;
    s.Close();
    return ok;
}
```

示例仅展示一次有界传输，完整 HTTP 响应需要由调用方持续读取并验证分帧。调用方在所有路径上负责关闭 `fd` 和释放 `trust`，可在同一所有者内复用配置；单一流不得交叉使用多个线程。创建失败不会关闭 TCP 套接字，且已尝试 TLS 后**绝不**复用为明文连接。`Open` 将套接字设为非阻塞，不复原。

## 契约

- `Tls.NowMs()` 使用 `Time.NowUs() / 1000` 单调时钟，**不是** `Time.NowMs()` 墙钟。同步 API 接收同一时钟上的绝对截止时刻，剩余预算须在 1–60000 ms 内。一个操作链应复用同一个截止时刻。
- `Open(fd,name,config,deadlineMs)` 要求合法的 ASCII DNS 名或 IPv4 文本；前置语法检查不代替 TLS 主机名验证。必须检查 `ok`。失败的错误文本不含名称、地址和数据。空占位符用 `Tls.Empty()`。
- 事件循环使用 `Begin(fd,name,config,deadlineMs)` 和 `AdvanceHandshake(deadlineMs)`，沿用同一截止时刻。返回 0 表示等待，1 代表成功，-1 表示失败。启用 HTTPS 上游时，`Https.BeginTunnel` 的 `AdvanceOpen()` 同时要求握手和 CONNECT 成功。取消时先调用端点的 `Release()`，再由网关关闭原始 TCP 描述符。
- `TryRead(dst,offset,count)`、`TryWrite(src,offset,count)` 操作引擎内的应用明文，返回正数表示进度，-1 表示需继续泵送，-2 表示失败。仅经认证的读端 EOF 返回 0，TCP 无通知截断是错误。区间必须完整落在缓冲区内，每次最多 16384 字节；短写保留后缀由调用方重试。
- `Pump()` 非阻塞、单轮预算有限，保留收发密文尾部，false 时应关闭流。`Interest()` 是底层 TCP 轮询掩码（1 读，2 写）。进入等待前及唤醒后均应尝试泵送和读取，不能只依赖新读事件：已有明文即使无新事件也可读取。消费者背压时不要丢弃未发往下游的明文。调用方自行实施总超时、空闲超时和公平调度。
- `ReadSome` 在期限内至多返回一段明文；`WriteAll` 成功表示密文已提交 TCP，不代表对端已处理。同步超时会销毁会话，禁止重试回退。
- `ShutdownWrite()` 请求 close-notify，不关闭读向。持续调用 `Pump()` 到 `Flushed()` 后，反向仍可读。`Close()` 幂等，只尝试非阻塞发出通知并释放 TLS 会话，不保证排空。
- Wang 的 VM、WBC 和不同原生目标的安全配置能力不同。该适配模块不引用原生专用的 `Net.TlsClientConfig` 构造器；不能据此推断 VM/WBC 可使用 HTTP/1.1 ALPN 或 Windows GUI 已可与安全运行时合并。

本地执行 `wang check src/transport/Tls.wang` 和 `wang test src/transport/Tls.test.wang --strict`；测试可加 `--wbc` 或 `--native`。模块测试覆盖输入、空流、失败及所有权。实际 TLS 握手、错误证书拒绝和端到端数据必须另以原生程序与隔离测试服务器验证。
