# Why

DNS misses, upstream connects and protocol exchanges block a shared gateway thread. A single slow peer can stall established streams, new handshakes and shutdown.

## What Changes

Drive pending DNS, TCP, upstream and UDP setup with bounded per-tick progress. Keep endpoint ownership within the network task and test progress under controlled stalls.
