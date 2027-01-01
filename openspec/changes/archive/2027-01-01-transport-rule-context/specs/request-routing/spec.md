## ADDED Requirements

### Requirement: Transport-aware routing
The listener SHALL use actual network, inbound type, source, destination and listener ports for NETWORK, IN-TYPE, SRC-PORT, DST-PORT and IN-PORT rules. It MUST preserve ordered first-match semantics and the original rule text. DOMAIN-WILDCARD and bounded AND, OR and NOT expressions SHALL compile without DNS or side effects. Invalid conditions MUST reject the entire candidate before changing a running listener.

#### Scenario: Distinguish requests for one destination
- **WHEN** HTTP, SOCKS TCP and SOCKS UDP requests use the same host with different metadata
- **THEN** each follows its first matching route and a denied request never reaches its destination

#### Scenario: Missing metadata
- **WHEN** a diagnostic query cannot determine the selected rule because required context was omitted
- **THEN** the query reports missing context rather than guessing a later action

### Requirement: Presentation order
The desktop SHALL allow sorting filtered rules by original order, type, policy and value without changing their original indices or routing priority.

#### Scenario: Sort a list
- **WHEN** the user changes sort order on the rules page
- **THEN** the rules retain the original subscription indices, complete logical payload and named actions, and the listener is not reconfigured
