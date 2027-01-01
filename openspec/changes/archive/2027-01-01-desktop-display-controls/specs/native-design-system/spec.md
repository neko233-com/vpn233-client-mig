## ADDED Requirements

### Requirement: Desktop appearance selection
The Windows x64 and Apple Silicon client SHALL switch between light and dark palettes without changing control geometry, resetting navigation or restarting the network worker. Only appearance and diagnostic preferences may be saved separately. Startup MUST NOT create preferences without a user action.

#### Scenario: Reopen after a change
- **WHEN** a user selects dark mode and closes the app
- **THEN** the next launch in the same workspace uses dark colors on all pages

#### Scenario: Preference conflict
- **WHEN** the preferences cannot be read or have changed outside the running session
- **THEN** the desktop keeps working without overwriting the unrecognized file
