# HTTP/1.1 原生分帧适配

[wang-http](https://github.com/neko233-com/wang-http) 是 Wang 的 HTTP 二方库。这里不是另一套对外发布的包：当前桌面安全运行时需要保留 CONNECT 头后的数据，并且不能依赖 Windows 安全构建未提供的运行时符号。本文件记录应用内部的有界单响应适配。只使用内建 Binary，不建立连接、不认证 TLS、不跟随重定向。

```wang
import "transport/Http1.wang" as Http1;

fn main() {
    const response = Http1.New(262144, false);
    const data = b"HTTP/1.1 200 OK\r\nContent-Length: 3\r\n\r\nabc";
    response.Feed(data, data.Len());
    Assert(response.done && response.error == "");
    AssertEq(response.body.AsString(), "abc");
}
```

- `New(limit, false)` 接受 200，支持 Content-Length、HTTP/1.1 chunked 和由对端正常关闭定界的正文。限制为 0–262144 字节。用途是单次请求，遇到额外数据、冲突长度、异常分块、非 identity 内容编码或非 ASCII 头部均拒绝。
- `New(0, true)` 接受 2xx CONNECT 响应，头结束即完成。只喂入一个字节，检查完成状态后再读取；不要把后续隧道字节交给解析器。拒绝非零长度或分块的 CONNECT 响应。
- `Feed(data, count)` 只读取缓冲区开头的 count 字节，可任意分片。状态行、头和尾部合计不超过 16 KiB，分块元数据另外限制 64 KiB。调用方仍需设定总超时。
- 只要 `!done && error == ""` 就继续读取。仅在传输明确报告经过认证的正常 EOF 时调用 `Finish()`；断线、TLS 截断、超时或读错误必须直接丢弃响应。
- 只在 `done && error == ""` 时读取 `body`、`status`、`usage`。usage 是去除首尾空白的 Subscription-Userinfo 值，仍应按不可信输入校验。错误是固定文本，不携带响应原文。

独立测试：`wang test src/transport/Http1.test.wang --strict`，另加 `--native` 或 `--wbc` 验证其他后端。
