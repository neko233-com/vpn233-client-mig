## Why
The desktop can time all nodes, but cannot retest just one node or a group. Changing the selected group while a batch runs should not cause unrelated nodes to be contacted, reordered on press or shown as pending.

## What Changes
- Add single-node, current group and filtered-subset actions alongside explicit test-all.
- Make in-flight lookup, connect and handshake cancellation prompt.
- Restore four ordering modes for the whole result set.
