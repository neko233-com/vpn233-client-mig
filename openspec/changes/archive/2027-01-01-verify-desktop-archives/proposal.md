# Why

The Windows desktop target is currently a console executable in a compiler output directory. The package checks do not start the actual applications extracted from the archives.

## What Changes

Build a GUI-subsystem Windows desktop ZIP and validate both native ZIP layouts, contents, checksums, embedded version and real launch. Keep preview artifacts separate from releases, CLI tools and library distributions.
