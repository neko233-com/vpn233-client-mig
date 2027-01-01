# desktop-targets Specification

## Purpose

Constrain the supported desktop matrix and distinguish packaging from native execution.

## Requirements

### Requirement: Desktop-only matrix
Build and test entry points SHALL target only Windows x64 and macOS arm64. No Linux build or Linux test job may be required. Desktop-only targets supersede the old release platform list; archived artifacts are not new build targets.

#### Scenario: Running checks on Windows
- **WHEN** the developer runs desktop validation
- **THEN** it tests Windows native artifacts without a Linux VM and can cross-build Apple Silicon packages

#### Scenario: Reporting a Mac build
- **WHEN** only Mach-O structure and target have been verified
- **THEN** native macOS runtime acceptance remains pending
