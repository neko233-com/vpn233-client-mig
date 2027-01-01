## Design

Keep sockets owned by one network worker. Stable monotonically assigned IDs, never row numbers, are commands. A bounded channel transports snapshots; live rows replace previous rows, closures and logs are deltas retained until handed off. Flush remaining records on shutdown. Bound in-memory state on both sides. Keep the CLI renderer-free. The observer does not infer OS process identities from a socket address.

Use separately packaged WangGUI charts and shared control primitives. Confirm disruptive actions, suppress stale pointer releases, and avoid hidden process or proxy changes.
