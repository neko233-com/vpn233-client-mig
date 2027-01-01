## MODIFIED Requirements

### Requirement: Independent style packages
Each supported visual style SHALL have its own WangGUI package, control rendering, palette, metadata, documentation and tests. The VPN233 desktop SHALL use only Mono with the legacy Chinese application layout.

#### Scenario: Alternate desktop build
- **WHEN** building the desktop
- **THEN** only the legacy-style client is built; alternate themes are confined to gallery examples

#### Scenario: Alternate gallery build
- **WHEN** the independent gallery selects Retro instead of Mono
- **THEN** it demonstrates the alternate controls without changing the VPN233 desktop or producing a Retro client

#### Scenario: No style in the CLI
- **WHEN** the headless proxy is checked
- **THEN** its dependency graph excludes the style packages
