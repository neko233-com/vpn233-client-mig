## ADDED Requirements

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
