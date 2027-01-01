## ADDED Requirements

### Requirement: Network ownership
The application SHALL use compiler-owned TLS and SHALL NOT advertise local compatibility adapters as released language packages.

#### Scenario: Checking dependency identities
- **WHEN** the client dependency graph is inspected
- **THEN** the local HTTP framing and TLS stream helpers have no independent package or release identities
