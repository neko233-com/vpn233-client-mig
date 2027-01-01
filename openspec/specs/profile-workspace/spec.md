# profile-workspace Specification

## Purpose

Manage selected local profiles and desktop preferences without rewriting YAML, losing existing tunnels or acknowledging a failed switch.

## Requirements

### Requirement: Local profile ownership
The desktop SHALL allow adding, switching, reloading and forgetting local YAML references, without writing, moving or deleting the referenced files.

#### Scenario: Clean first launch
- **WHEN** the desktop starts without a profile or saved state
- **THEN** it presents a working import action and does not listen or fabricate an active configuration

#### Scenario: Restore
- **WHEN** the user opens a saved workspace
- **THEN** the selected local path and node are restored after validation, without auto-starting the listener

### Requirement: Transactional live configuration
The worker SHALL acknowledge only valid profile, node, DNS and port changes and retain existing connections.

#### Scenario: Occupied replacement port
- **WHEN** the requested port is unavailable
- **THEN** the old listener, routes and accepted UI selection remain unchanged

#### Scenario: Change active upstream
- **WHEN** the worker accepts another node
- **THEN** new requests use that node, and existing streams keep their original route and counters

### Requirement: Editor reuse
Both visual frameworks SHALL render the same business-independent, bounded single-line editor.

#### Scenario: Edited Unicode path
- **WHEN** the user inserts text or moves the caret across a multi-byte character
- **THEN** the editor keeps complete characters and never adds a second line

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

### Requirement: Current workspace format only
The desktop SHALL restore only the current Wang catalog format. It MUST NOT migrate older formats or overwrite an incompatible catalog.

#### Scenario: Incompatible catalog
- **WHEN** a saved catalog specifies an older or unknown format
- **THEN** the desktop does not restore its profile or settings and does not change the file, including after an explicit session-only profile import
