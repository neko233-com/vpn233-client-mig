## Why

The Wang app cannot refresh remote profiles or protect its link to an upstream HTTP proxy. Directly using the VM-only HTTP client would leave native desktop builds behind.

## What Changes

- Add a native verified TLS transport, bounded HTTP/1 response framing and explicit HTTPS profile sources.
- Add a TLS-protected CONNECT route, shared by CLI and desktop, without changing existing direct or cleartext protocols.
- Load trust only from a separate, operator-supplied DER root. No private subscription URL in the command line, snapshots, logs, or build output.
- Verify with disposable certificates, real isolated servers and refusal tests.
