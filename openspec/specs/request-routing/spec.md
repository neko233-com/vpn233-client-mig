# request-routing Specification

## Purpose

Route supported browser and tunnel traffic to the explicitly selected policy while keeping each transaction and stream isolated.

## Requirements

### Requirement: Forward HTTP requests
The listener SHALL accept absolute-form HTTP requests, enforce the same routing decisions as CONNECT, derive authority from the validated URI, strip hop-specific headers and preserve bounded request bodies. It SHALL NOT log paths, headers or payloads.

#### Scenario: Mixed listener
- **WHEN** a client sends a valid HTTP request through a configured route
- **THEN** the target observes an origin-form request and the client receives the origin response instead of a tunnel acknowledgement

#### Scenario: Invalid framing
- **WHEN** the request has conflicting length metadata or an unsupported transfer coding
- **THEN** it fails before dialing an upstream

### Requirement: Named route identity
The application SHALL resolve supported named nodes and select groups independently of the default proxy and reject unsupported or cyclic policies.

#### Scenario: Explicit named action
- **WHEN** the default proxy changes
- **THEN** a rule selecting a different explicit node continues to use that node

#### Scenario: Profile validation
- **WHEN** a profile contains an inline proxy map or inline selection list
- **THEN** it undergoes the same type, uniqueness and trust checks as block YAML

### Requirement: SOCKS5 UDP associations

The mixed listener SHALL support UDP ASSOCIATE from loopback, pin the client endpoint, apply policy to each datagram, forward DIRECT via IPv4 and support SOCKS5 upstreams explicitly allowing UDP. It SHALL discard fragments and untrusted replies, enforce bounded resources, terminate when the TCP control channel closes, and never silently fall back to direct.

#### Scenario: Mixed routes

- **WHEN** a client sends unfragmented UDP packets to destinations with direct, proxied and rejected rules
- **THEN** supported destinations receive the payload on the selected route, replies preserve SOCKS framing and blocked packets are not forwarded

#### Scenario: Association isolation

- **WHEN** a different client sends to an existing association or the controlling TCP connection closes
- **THEN** the relay drops unrelated packets and tears down the closed association

### Requirement: Transport-aware routing
The listener SHALL use actual network, inbound type, source, destination and listener ports for NETWORK, IN-TYPE, SRC-PORT, DST-PORT and IN-PORT rules. It MUST preserve ordered first-match semantics and the original rule text. DOMAIN-WILDCARD and bounded AND, OR and NOT expressions SHALL compile without DNS or side effects. Invalid conditions MUST reject the entire candidate before changing a running listener.

#### Scenario: Distinguish requests for one destination
- **WHEN** HTTP, SOCKS TCP and SOCKS UDP requests use the same host with different metadata
- **THEN** each follows its first matching route and a denied request never reaches its destination

#### Scenario: Missing metadata
- **WHEN** a diagnostic query cannot determine the selected rule because required context was omitted
- **THEN** the query reports missing context rather than guessing a later action

### Requirement: Presentation order
The desktop SHALL allow sorting filtered rules by original order, type, policy and value without changing their original indices or routing priority.

#### Scenario: Sort a list
- **WHEN** the user changes sort order on the rules page
- **THEN** the rules retain the original subscription indices, complete logical payload and named actions, and the listener is not reconfigured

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

### Requirement: Explicit ordered DNS resolution

The native gateway SHALL accept up to three explicitly configured IPv4 DNS endpoints. It MUST preserve the one-second overall lookup budget, use only the selected resolvers for local A lookups, and never send a proxied destination to them. A matching truncated UDP reply SHALL trigger bounded TCP retry to the same endpoint.

#### Scenario: Fallback
- **WHEN** an earlier resolver times out, encounters a transport failure or reports SERVFAIL
- **THEN** the next configured resolver may answer within the remaining deadline

#### Scenario: Negative answer
- **WHEN** a valid response states NXDOMAIN, NODATA or refusal
- **THEN** no other resolver is queried for that request

### Requirement: Expiring per-gateway cache

The network owner SHALL cache only validated positive results for no longer than the minimum TTL across the matched alias chain and address set. A zero TTL MUST prevent caching. Configuration changes and shutdown MUST clear cached addresses without writing them to disk.

#### Scenario: Resolver changed
- **WHEN** new settings are acknowledged
- **THEN** the next local lookup must not use addresses from the previous configuration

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
