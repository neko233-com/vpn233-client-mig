## Why

A single style-bound Controls package prevents a Wang application from choosing a full visual language without edits to application code.

## What Changes

- Separate Mono and Retro as independently consumable WangGUI packages; no third-party styles or binaries.
- Keep shared canvas, input, geometry and window layers free of application policy.
- Use compile-time package selection for a single-style desktop and exercise both in a standalone gallery.
