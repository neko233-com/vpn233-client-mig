# verified-https Specification

## Purpose

Keep HTTP and TLS ownership explicit, use verified compiler services and avoid competing application-owned packages.

## Requirements

### Requirement: Network ownership
The application SHALL use compiler-owned TLS and SHALL NOT advertise local compatibility adapters as released language packages.

#### Scenario: Checking dependency identities
- **WHEN** the client dependency graph is inspected
- **THEN** the local HTTP framing and TLS stream helpers have no independent package or release identities

### Requirement: Scheduled secure profile updates
A secure listener SHALL refresh only at its configured interval and SHALL NOT run overlapping downloads, change its bind during an automatic update, or log confidential profile data.

#### Scenario: Candidate rejected
- **WHEN** a refresh fails transport verification or introduces an invalid policy
- **THEN** the existing listener, policy selection and live streams are unaffected

#### Scenario: Serving during a download
- **WHEN** a valid refresh is due
- **THEN** the existing proxy continues to process I/O while the worker verifies and fetches the candidate and the committed policy only changes after validation
