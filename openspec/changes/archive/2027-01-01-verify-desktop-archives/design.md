## Design

Use Wang native app packaging on Windows. Build scripts are development tools only. Verify portable archives against compiler artifacts and a fixed entry list, then run the native application from an isolated extraction directory. Keep version and window checks independent of user resources and preferences. Neither checksums nor ad-hoc signatures are release signing.
