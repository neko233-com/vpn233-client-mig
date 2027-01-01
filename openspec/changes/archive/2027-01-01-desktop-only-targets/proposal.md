## Why

Only Windows x64 and Apple Silicon macOS are requested. Kiri is optional isolation, not a Linux platform target.

## What Changes

- Restrict builds, application acceptance and CI to Windows x64 and macOS arm64.
- Keep isolated networking tests on native hosts. No Linux release or tests.
- Distinguish cross-built application bundles from actual native launch receipts.
