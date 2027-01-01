# Why

The client only supports manual selection, so profiles with an explicit round-robin pool cannot be used.

## What Changes

Add bounded round-robin proxy groups, shared by all rule references, with per-protocol selection, connection-level stickiness and an honest read-only pool view.
