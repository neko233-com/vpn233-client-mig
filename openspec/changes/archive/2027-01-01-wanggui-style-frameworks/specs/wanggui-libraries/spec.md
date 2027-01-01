## ADDED Requirements

### Requirement: Independent style packages
Each supported visual style SHALL have its own WangGUI package, control rendering, palette, metadata, documentation and tests. Applications SHALL be able to use one style without including another.

#### Scenario: Alternate desktop build
- **WHEN** the same desktop selects Retro instead of Mono
- **THEN** it retains the same behavior, and native control geometry and decoration change independently of palette

#### Scenario: No style in the CLI
- **WHEN** the headless proxy is checked
- **THEN** its dependency graph excludes the style packages
