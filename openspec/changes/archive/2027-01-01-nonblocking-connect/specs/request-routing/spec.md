## ADDED Requirements

### Requirement: Nonblocking connection setup
The gateway SHALL continue serving unrelated clients while waiting for DNS, TCP establishment or upstream negotiation. All pending handles MUST have one owner, a finite deadline and a cleanup path. The gateway MUST preserve request boundaries and cannot report success before verifying the selected upstream.

#### Scenario: Stalled upstream
- **WHEN** an upstream accepts the link but withholds its response
- **THEN** established streams can exchange bytes and other requests can complete before that response arrives

#### Scenario: Policy replacement during setup
- **WHEN** a replacement policy is accepted while a request is awaiting its route
- **THEN** incomplete setup on the old route is cancelled without switching the pending request to a different destination, while established TCP streams continue

#### Scenario: Stopped listener
- **WHEN** the listener stops with outstanding operations
- **THEN** the operations release their handles without awaiting their remote deadlines
