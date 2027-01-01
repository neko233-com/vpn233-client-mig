## Design

RFC 1928 sections 6 and 7. Separate TCP control and loopback UDP relay per association. Use the existing event loop and bounded nonblocking UDP I/O. Only allow configured SOCKS5 UDP upstreams. Validate source endpoints, keep data sockets separate, count successful payload bytes and close dependent sockets together. No payload logging. Verify on Windows x64 and macOS arm64 with real local sockets.
