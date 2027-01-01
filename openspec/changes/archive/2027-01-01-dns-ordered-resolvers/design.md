## Design

Keep the same workspace and worker fields. Use comma-separated literals, unicast IPv4 port 53 or 127.0.0.1 with a custom port. Divide a single deadline across endpoints. Validate response origin, transaction and question before any answer or TCP retry. Cache up to 128 positive bindings for at most 300 seconds using monotonic time. No implicit DNS, background probing or negative cache. Exercise local responders on the two native targets.
