## ADDED Requirements

### Requirement: Session traffic rankings
The desktop SHALL rank traffic by target host and by the actual egress, using successful writes, not connection lifetime or retained history. It SHALL bound the number of retained labels and count excess traffic under a separate aggregate. It SHALL NOT retain payloads or persist traffic.

#### Scenario: Closing many connections
- **WHEN** more than 300 connections have transferred data and the user clears closed history
- **THEN** the rankings still account for all transferred bytes in both directions

#### Scenario: Shared UDP association
- **WHEN** one UDP association sends to different destinations through different egresses
- **THEN** each successful send and reply is counted against the corresponding host and egress without counting SOCKS framing or assigning earlier bytes to the last target

#### Scenario: User clears statistics
- **WHEN** a user confirms clearing the traffic view during a transfer
- **THEN** the traffic view counts only later updates without disconnecting the stream, changing lifetime counters or erasing log and connection history

#### Scenario: Listener stops
- **WHEN** a worker exits
- **THEN** live rates and chart samples reset without losing final usage or closed records
