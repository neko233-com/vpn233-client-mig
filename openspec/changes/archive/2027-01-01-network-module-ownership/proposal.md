## Why

The existing Wang HTTP package and compiler TLS provider own the network APIs. Avoid adding competing distribution names to the ecosystem.

## What Changes

- Remove duplicate client-owned library identities and keep the tested bounded HTTP/1 and TLS stream glue internal until the language interfaces can replace it.
- Preserve native transport behavior and test coverage.
