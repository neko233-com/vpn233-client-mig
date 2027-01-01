## Why
A saved v1 Wang catalog could be silently re-encoded as v2. The desktop must not migrate earlier workspaces.

## What Changes
- Reject non-current catalogs without selecting any of their profiles or replacing the file.
- Keep explicit local YAML input and current-format restore.
