# Why

The mixed listener forwards both TCP and UDP but only uses the destination hostname to choose rules. The rule list also lacks the original presentation sorting.

## What Changes

Compile bounded transport and boolean rules, evaluate them from real sockets, use the same plan for CLI diagnostics and restore view-only rule sorting.
