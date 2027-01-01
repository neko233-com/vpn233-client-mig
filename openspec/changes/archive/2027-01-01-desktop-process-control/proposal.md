## Why
The original application let a user see and manage its running proxy. In the Wang desktop the gateway is a task inside the UI process. Stopping or restarting must not terminate the application or imply a separate process.

## What Changes
- Add an in-process runtime page with measured uptime, actual gateway state, listener and live counts.
- Confirm destructive actions and restart only after the previous worker has stopped and joined.
- Retain local choices; no process scanning, shell helpers, legacy data or system proxy changes.
