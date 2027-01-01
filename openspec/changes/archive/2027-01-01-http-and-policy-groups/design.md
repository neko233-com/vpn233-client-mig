## Approach

Use the built-in URI validator and an incremental bounded parser. Rebuild per-hop request metadata; limit each upload to a single transaction. Do not expose request targets beyond the routed authority. Do not implement alternate URI, trust or DNS fallbacks. Validate a complete node/group graph on configuration changes, map each action to a concrete exit, and preserve existing connections. Use only Windows x64 native and macOS arm64 builds.
