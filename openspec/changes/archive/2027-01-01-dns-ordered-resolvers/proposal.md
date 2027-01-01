# Why

Repeated DNS lookups block the proxy, a single unavailable resolver prevents direct connections, and truncated responses are discarded.

## What Changes

Provide bounded sequential IPv4 resolver selection, same-server TCP retry on truncation, and a positive in-memory cache restricted to the network owner. Retain explicit DNS opt-in and proxy destination privacy.
