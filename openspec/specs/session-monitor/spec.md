# session-monitor Specification

## Purpose

Make live TCP sessions observable and controllable without saving traffic data or sampling away short connections.

## Requirements

### Requirement: Real connection lifecycle
The gateway SHALL keep stable IDs for live streams and record final counters exactly once. Closing one or all streams SHALL leave the listener usable.

#### Scenario: Closing a live connection
- **WHEN** the user closes an identified tunnel
- **THEN** both endpoints close and its final totals, route, target and end time enter volatile history

#### Scenario: Stale selection
- **WHEN** a previously selected stream has already ended
- **THEN** a replacement stream at the same row is unaffected

### Requirement: Bounded monitoring
The UI SHALL show real active sessions, the latest 300 closed records and up to 800 diagnostic entries in memory. No payload, credentials, profile source or persistent log is collected.

#### Scenario: Burst of short connections
- **WHEN** connections open and close between refreshes
- **THEN** their final records remain available up to the retention bound

### Requirement: Reusable traffic display
Traffic charts SHALL consume measured upload and download counters, derive rates with elapsed time and retain at most 120 samples. Drawing code SHALL be usable by another application with no networking.

#### Scenario: Short series
- **WHEN** fewer than 120 samples exist
- **THEN** samples span the plot without synthetic history
