## Approach
Isolate the rewrite from dirty work and the live system proxy. Use a single package with bounded protocol parsing, explicit route decisions, loopback TCP and in-process binary relay. Keep environment-dependent integrations separate. No FFI or fallbacks to legacy programs. Use fresh, synthetic local fixtures. Do not publish replacement binaries until parity gates pass.
