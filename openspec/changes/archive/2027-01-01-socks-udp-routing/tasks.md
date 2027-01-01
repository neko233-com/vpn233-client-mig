## 1. UDP forwarding

- [x] 1.1 Implement command, datagram validation and upstream negotiation
- [x] 1.2 Route and monitor associations in the mixed listener
- [x] 1.3 Verify direct and upstream forwarding and negative cases on real sockets
- [x] 1.4 Verify both desktop targets and update docs
## Verification

[Windows x64 and macOS arm64](https://github.com/neko233-com/vpn233-client-mig/actions/runs/53095272543) at 75e1cf2: each ran 122 VM, WBC and native tests per backend, ten desktop pages, and two real loopback workers. UDP checks include direct and SOCKS5 routes, named groups, policy changes, source pinning and reply filtering, TCP control lifetime, byte accounting, mixed UDP/TCP stable IDs and shutdown.
