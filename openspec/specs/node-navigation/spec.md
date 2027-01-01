# node-navigation Specification

## Purpose

Let users explore the current selection group offline and make an explicit choice using fresh, protocol-aware tunnel timings.

## Requirements

### Requirement: Local globe
The map SHALL group configured node names into approximate locations offline, use matching orthographic projection for drawing and picking, and not invent a location for unknown names.

#### Scenario: Rotate
- **WHEN** the user drags or resets the globe
- **THEN** longitude wraps and back-facing points are not selectable

#### Scenario: Region preview
- **WHEN** a region is first selected
- **THEN** the map centers it without switching the active node

### Requirement: Measured node selection
Node measurements SHALL run only on explicit user action, use a fixed endpoint through configured proxy protocols, and not claim service reachability. Failed and unmeasured entries MUST NOT be rated faster than a measured node.

#### Scenario: Old batch
- **WHEN** the profile is replaced during a measurement
- **THEN** stale results cannot affect the current profile

#### Scenario: Regional selection
- **WHEN** the same region is activated again
- **THEN** the best measured eligible member can be applied through the existing transactional selection path

### Requirement: Scoped manual tunnel measurements
The desktop SHALL freeze the exact user-selected set at dispatch. Single-node testing MUST NOT change the route. Current-group tests SHALL include only direct concrete members, excluding policy tokens and nested groups. Nonempty searches restrict grouped measurements to matching members across all pages. Results outside the scope SHALL remain unchanged.

#### Scenario: Filtered group
- **WHEN** a group contains a policy alias, unmatched proxies and multiple matching concrete nodes
- **THEN** only those matching concrete nodes are measured and the displayed progress denominator is the frozen count

#### Scenario: Cancel or close
- **WHEN** the user cancels testing or exits while a peer withholds its handshake or a DNS answer
- **THEN** pending work is released without waiting for peer timeouts, no further candidates start and late measurements cannot change the next generation

### Requirement: Node list ordering
Node ordering SHALL support subscription order, latency, name and inferred region and SHALL sort filtered results before pagination. Inferred region MUST use the existing offline map data, not a network lookup.

#### Scenario: Rerank
- **WHEN** a batch completes in latency order
- **THEN** successful timings sort ahead of unavailable entries and a stale pointer press cannot select a replacement node
