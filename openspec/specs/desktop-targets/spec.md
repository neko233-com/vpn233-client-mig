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

### Requirement: Isolated desktop preview archives

The desktop preview SHALL build a Windows x64 GUI program and a macOS arm64 app, each in an allowlisted ZIP with its font notice and a separate SHA-256 checksum. Archives MUST NOT include build intermediates, settings, profiles, log files, framework executables or command-line utilities. No release or installation is implied.

#### Scenario: Start the extracted client
- **WHEN** native verification runs for either target
- **THEN** it verifies the checksum, exact archive layout and version, extracts to a new temporary directory, starts the packaged executable, checks real native window presentation and exits without modifying user state

#### Scenario: Invalid archive
- **WHEN** the ZIP is damaged, contains an unexpected entry or has a mismatched checksum
- **THEN** verification fails before any program from it can run

### Requirement: Desktop diagnostic startup

Desktop and CLI version strings SHALL agree with the Wang package. The desktop SHALL expose a bounded, non-activating check that does not open user data, start a listener or write settings.

#### Scenario: Check native rendering
- **WHEN** the packaged desktop is started with --check-window
- **THEN** it confirms window creation and commits two distinct frames before closing with a diagnostic exit code
