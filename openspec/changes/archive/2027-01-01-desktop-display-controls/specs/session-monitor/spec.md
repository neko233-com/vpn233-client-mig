## ADDED Requirements

### Requirement: Live diagnostic level
The desktop SHALL support silent, error, warning, info and debug thresholds at the source. A threshold change MUST NOT discard existing log history, stop the listener, reset connections or persist diagnostic content.

#### Scenario: Suppress new logs
- **WHEN** the user switches to silent
- **THEN** subsequent worker events no longer produce diagnostic lines and connection accounting continues

#### Scenario: Inspect a match
- **WHEN** debug is active
- **THEN** matching traffic adds only the protocol and matching rule number to the trace, never payloads or subscription data
