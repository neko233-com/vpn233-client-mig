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
