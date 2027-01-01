## Why

The application must consume reviewed immutable versions of the frameworks instead of being their development or release repository.

## What Changes

- Separate framework source ownership, tests, independent version tags and ZIP-only distribution from client maintenance.
- Stage only verified versioned sources, preserve license and documentation, and reject runtime binaries in package artifacts.
- Keep the application build reproducible, including both desktop styles. Application executables are distinct products.
