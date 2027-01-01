## ADDED Requirements

### Requirement: Round-robin proxy groups

The client SHALL compile explicit load-balance groups with strategy round-robin over concrete upstreams. Manual groups MAY select a pool. TCP connection attempts SHALL cycle through the eligible pool in declaration order. UDP SHALL rotate by association and pool using only explicitly UDP-enabled SOCKS5 nodes. Neither protocol may silently fall back to direct on failure.

#### Scenario: Multiple references
- **WHEN** multiple rules or selected aliases point at the same pool
- **THEN** new connections share the pool cursor and existing streams keep their original endpoints

#### Scenario: UDP association
- **WHEN** a client submits multiple datagrams for a pool and later opens a second association
- **THEN** the first keeps its selected UDP relay and the second uses the next eligible member

#### Scenario: Read-only diagnostics
- **WHEN** a user views a pool on the node page or invokes explain
- **THEN** the client identifies the strategy without implying a fixed selection, mutating the live cursor or allowing manual overrides

#### Scenario: Configuration errors
- **WHEN** the candidate contains a malformed pool, unknown strategy, ineligible enabled endpoint or manual pool override
- **THEN** activation fails and the live plan is retained
