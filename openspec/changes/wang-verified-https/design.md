## Approach

Build first-party Wang modules on the compiler-provided TLS record API. Use bounded buffering, explicit deadlines, single-owner session lifetimes and a locally supplied CA; never expose trust configuration as a YAML file path. No redirects or HTTP downgrade. Keep legacy subscriptions and settings intact. Validate actual native binaries on isolated loopback, not just VM syntax or an API declaration.

## Current platform split

The standalone HTTPS fetch tool only writes new operator-named files. It never applies a profile; the ordinary CLI and desktop parser validate local YAML before use. The secure CLI validates downloaded YAML before listening. The native Window and TLS profiles cannot currently be linked together by Wang 1.1.0. Keep these capabilities separate and fail closed on unsupported inputs. This is not full feature parity.
