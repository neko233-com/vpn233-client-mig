## Why

Replace Go/MyGo and the downloaded core with an independently implemented Wang client. Preserve the existing installed product and user data until equivalent behavior is verified.

## What Changes

- Launch from a Wang-only package on the v0.9.35 baseline, using only platform and built-in Wang APIs.
- Build local proxy, routing, configuration, diagnostics and interaction in independent lanes. Validate against isolated native loopback fixtures.
- **BREAKING**: do not ship old installers or auto-install this branch while desktop, subscriptions and tunnel parity remain incomplete.

## Impact

- Affected specs: wang-runtime; legacy product requirements remain parity targets.
- Affected code: client, build and release, documentation.
