## ADDED Requirements

### Requirement: Standalone local runtime
The client SHALL use Wang application sources with no third-party packages, external core, helper process or implicit system network changes.

#### Scenario: Clean start
- **WHEN** a user asks for help or inspects a profile
- **THEN** no subscription is modified and no proxy is installed

### Requirement: Explicit routes
The local proxy SHALL bind only to loopback, respect reject rules and never silently downgrade a failed upstream route to direct.

#### Scenario: Blocked destination
- **WHEN** a matching reject rule is applied to a tunnel request
- **THEN** the request fails before dialing its destination

### Requirement: Reproducible validation
The project SHALL run isolated checks on native Windows x64 and macOS arm64 hosts without requiring live subscriptions.

#### Scenario: Offline verification
- **WHEN** the checked toolchain and test fixtures are present
- **THEN** loopback validation requires no public endpoints or user profiles
