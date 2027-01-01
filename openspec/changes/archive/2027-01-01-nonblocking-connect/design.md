## Design

Use Wang nonblocking sockets and TryTcpOpenStart/Finish in the network owner, not one OS task per connection. Bound each pass through DNS, connect and handshake states; preserve exact reads and response framing. Cancel pending work only after validating replacement settings. Reuse the single-thread cache and cap associations and TCP work. Keep TLS imports out of desktop builds and test the secure path on Apple Silicon.
