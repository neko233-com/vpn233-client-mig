## Decisions

Use an application-local settings file in the Wang filesystem sandbox, independent of the legacy installation. Store references and choices only, never configuration text, credentials, subscription addresses, trust roots, or traffic. Candidate changes stay separate from the last accepted state; a one-at-a-time channel carries them to the network owner. Bind a replacement before closing the previous listener and do not reopen active tunnels. Keep disk IO outside rendering. Desktop-only native fixtures use disposable directories and ephemeral loopback ports.
