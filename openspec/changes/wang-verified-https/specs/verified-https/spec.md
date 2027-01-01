## ADDED Requirements

### Requirement: Verified TLS transport
The application SHALL authenticate a TLS peer against an explicitly provided trust root and its expected name before transmitting application data. A TLS failure SHALL NOT cause a plaintext retry or direct fallback.

#### Scenario: Wrong certificate name
- **WHEN** the certificate does not identify the requested hostname
- **THEN** the operation fails before sending the request target

### Requirement: Bounded HTTPS subscriptions
The application SHALL accept an explicit local URL descriptor, require HTTPS, limit response bytes, validate profile syntax and routing, and keep private links out of diagnostics.

#### Scenario: Invalid remote response
- **WHEN** the server redirects or returns an incomplete, too large or invalid profile
- **THEN** the new configuration is not activated and its contents are not logged

### Requirement: Encrypted upstream
An HTTPS route SHALL tunnel TCP over a certificate-verified HTTP CONNECT channel with independent streaming in both directions.

#### Scenario: CONNECT accepted
- **WHEN** a client establishes a tunnel and sends binary data through a verified upstream
- **THEN** the destination bytes are relayed in order and session statistics count application data rather than TLS records
