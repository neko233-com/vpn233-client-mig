## ADDED Requirements

### Requirement: In-process gateway lifecycle
The desktop SHALL expose a process page representing one client process and its embedded proxy. It SHALL distinguish offline, starting, running and failed states, and show the active listener and connection count only from a running session.

#### Scenario: Stop or exit
- **WHEN** a user requests stopping the running gateway or exiting the application
- **THEN** the desktop asks for confirmation, cancellation keeps the current session and confirmed stop leaves the client open

#### Scenario: Restart
- **WHEN** the user confirms restart with an active gateway and no pending configuration change
- **THEN** the desktop stops and joins the old worker before starting a new one using the accepted in-memory configuration, and reports a bind failure without claiming success

#### Scenario: Pending changes
- **WHEN** the desktop has an unacknowledged configuration transaction
- **THEN** the process page cannot interrupt that transaction with a restart or stop
