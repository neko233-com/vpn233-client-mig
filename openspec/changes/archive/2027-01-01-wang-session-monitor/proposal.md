## Why

The desktop lacks the original connection controls, bounded history, directional traffic and session diagnostics. The real in-process relay, not polling a legacy controller or simulated data, must drive these views.

## What Changes

- Record actual forwarded TCP bytes, stable connection identity, timing, endpoint and route. Allow targeted and bulk closure without affecting the listener.
- Show searchable activity and history, bounded session logs, and live upload/download curves.
- Extract reusable chart and filter UI primitives into WangGUI, with independent tests.
