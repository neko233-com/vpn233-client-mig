## ADDED Requirements

### Requirement: SOCKS5 UDP associations

The mixed listener SHALL support UDP ASSOCIATE from loopback, pin the client endpoint, apply policy to each datagram, forward DIRECT via IPv4 and support SOCKS5 upstreams explicitly allowing UDP. It SHALL discard fragments and untrusted replies, enforce bounded resources, terminate when the TCP control channel closes, and never silently fall back to direct.

#### Scenario: Mixed routes

- **WHEN** a client sends unfragmented UDP packets to destinations with direct, proxied and rejected rules
- **THEN** supported destinations receive the payload on the selected route, replies preserve SOCKS framing and blocked packets are not forwarded

#### Scenario: Association isolation

- **WHEN** a different client sends to an existing association or the controlling TCP connection closes
- **THEN** the relay drops unrelated packets and tears down the closed association
