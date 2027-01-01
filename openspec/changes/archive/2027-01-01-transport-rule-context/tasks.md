## 1. Implementation

- [x] 1.1 Extend rule compilation and validate negative cases
- [x] 1.2 Integrate TCP, UDP and route/explain
- [x] 1.3 Restore the Chinese rule list and presentation sorting
- [x] 1.4 Test real sockets, rendering and native target builds

## Verification

[Windows x64 and macOS arm64](https://github.com/neko233-com/vpn233-client-mig/actions/runs/53097134599) at 02a7568: on each platform all 133 VM, WBC and native cases passed per backend. Native checks included mixed TCP/UDP loopback routing, reconfiguration refusal, CLI context errors, sorted rule list and original details.
