# node-navigation Specification

## Purpose

Let users explore the current selection group offline and make an explicit choice using fresh, protocol-aware tunnel timings.

## Requirements

### Requirement: Local globe
The map SHALL group configured node names into approximate locations offline, use matching orthographic projection for drawing and picking, and not invent a location for unknown names.

#### Scenario: Rotate
- **WHEN** the user drags or resets the globe
- **THEN** longitude wraps and back-facing points are not selectable

#### Scenario: Region preview
- **WHEN** a region is first selected
- **THEN** the map centers it without switching the active node

### Requirement: Measured node selection
Node measurements SHALL run only on explicit user action, use a fixed endpoint through configured proxy protocols, and not claim service reachability. Failed and unmeasured entries MUST NOT be rated faster than a measured node.

#### Scenario: Old batch
- **WHEN** the profile is replaced during a measurement
- **THEN** stale results cannot affect the current profile

#### Scenario: Regional selection
- **WHEN** the same region is activated again
- **THEN** the best measured eligible member can be applied through the existing transactional selection path
