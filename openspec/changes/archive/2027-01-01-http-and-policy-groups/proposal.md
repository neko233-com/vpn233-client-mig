## Why

The mixed listener only supports CONNECT and SOCKS. Many clients use absolute-form HTTP requests. Common subscriptions also express nodes as inline YAML maps and route by named nodes or selection groups, which cannot be safely collapsed to the global proxy.

## What Changes

- Route one absolute-form HTTP transaction per downstream connection, with bounded streaming and close semantics, while retaining transparent CONNECT and SOCKS5 tunnels.
- Support local flow-style maps/lists, named upstream policies and validated select groups, exposing actual group choices.
- Exercise protocol and policy selection with independent loopback peers, without live subscriptions.
