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
