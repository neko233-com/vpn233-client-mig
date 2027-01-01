## ADDED Requirements

### Requirement: User-initiated local file picker

The desktop SHALL enumerate eligible YAML names only upon request and only within the dedicated vpn233-profiles directory. It MUST NOT read unselected YAML bodies, discover old client data, or open external links. Manual relative path entry SHALL remain available.

#### Scenario: Choose one file
- **WHEN** a user browses locally and selects a valid file
- **THEN** the user can confirm that choice and use the same transaction as a manually entered path

#### Scenario: Cancel
- **WHEN** the user cancels the picker
- **THEN** the current configuration and original files remain unchanged

### Requirement: Create a single-node local profile

The desktop SHALL allow explicit creation of an HTTP or SOCKS5 node with a validated name, server and port. UDP MUST be opt-in for SOCKS5 only. Creation MUST be atomic and create-only. Validation, storage or activation failure MUST NOT replace a previous active profile.

#### Scenario: Existing name
- **WHEN** a file already exists at the requested name
- **THEN** the client reports the conflict and retains the original contents

#### Scenario: Active proxy
- **WHEN** the worker accepts a newly created profile
- **THEN** the selection changes only after acknowledgement and persists across restart
