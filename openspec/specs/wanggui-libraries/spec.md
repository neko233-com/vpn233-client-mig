# wanggui-libraries Specification

## Purpose

Keep drawing, interaction and native presentation reusable by unrelated Wang applications without coupling them to the client or network runtime.

## Requirements

### Requirement: Reusable local components
UI libraries SHALL use local Wang sources and built-ins only and SHALL NOT depend on the client.

#### Scenario: Independent application
- **WHEN** a separate application renders a panel and handles a button press
- **THEN** it can use the UI packages without importing application sources or opening a socket

### Requirement: Consistent control geometry
Interactive elements SHALL derive painting and hit testing from shared bounds.

#### Scenario: Button edge
- **WHEN** a point is exactly on the exclusive right or bottom edge
- **THEN** the button is not activated

### Requirement: Application integration
The client SHALL preserve navigation, selection restrictions, paging and exit confirmation after extraction.

#### Scenario: Busy node list
- **WHEN** the proxy is active
- **THEN** clicking another node does not change the selection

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
