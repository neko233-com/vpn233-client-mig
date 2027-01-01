## Why
The current ranking loses bytes when a closed record is evicted and can mislabel traffic from multi-destination UDP associations. The user needs session traffic attribution that agrees with measured counters.

## What Changes
- Track actual directional bytes by host and actual egress, independent of connection history.
- Add a sortable, paged traffic view with user-confirmed reset and separate real-time chart.
- Stop showing stale rates and curves after the worker stops. No invented process attribution.
