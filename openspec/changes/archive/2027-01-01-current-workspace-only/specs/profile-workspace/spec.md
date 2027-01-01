## ADDED Requirements

### Requirement: Current workspace format only
The desktop SHALL restore only the current Wang catalog format. It MUST NOT migrate older formats or overwrite an incompatible catalog.

#### Scenario: Incompatible catalog
- **WHEN** a saved catalog specifies an older or unknown format
- **THEN** the desktop does not restore its profile or settings and does not change the file, including after an explicit session-only profile import
