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

### Requirement: Live diagnostic level
The desktop SHALL support silent, error, warning, info and debug thresholds at the source. A threshold change MUST NOT discard existing log history, stop the listener, reset connections or persist diagnostic content.

#### Scenario: Suppress new logs
- **WHEN** the user switches to silent
- **THEN** subsequent worker events no longer produce diagnostic lines and connection accounting continues

#### Scenario: Inspect a match
- **WHEN** debug is active
- **THEN** matching traffic adds only the protocol and matching rule number to the trace, never payloads or subscription data

### Requirement: Session traffic rankings
The desktop SHALL rank traffic by target host and by the actual egress, using successful writes, not connection lifetime or retained history. It SHALL bound the number of retained labels and count excess traffic under a separate aggregate. It SHALL NOT retain payloads or persist traffic.

#### Scenario: Closing many connections
- **WHEN** more than 300 connections have transferred data and the user clears closed history
- **THEN** the rankings still account for all transferred bytes in both directions

#### Scenario: Shared UDP association
- **WHEN** one UDP association sends to different destinations through different egresses
- **THEN** each successful send and reply is counted against the corresponding host and egress without counting SOCKS framing or assigning earlier bytes to the last target

#### Scenario: User clears statistics
- **WHEN** a user confirms clearing the traffic view during a transfer
- **THEN** the traffic view counts only later updates without disconnecting the stream, changing lifetime counters or erasing log and connection history

#### Scenario: Listener stops
- **WHEN** a worker exits
- **THEN** live rates and chart samples reset without losing final usage or closed records
