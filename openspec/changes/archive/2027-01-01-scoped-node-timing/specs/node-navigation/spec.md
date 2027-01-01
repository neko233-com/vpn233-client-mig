## ADDED Requirements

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
