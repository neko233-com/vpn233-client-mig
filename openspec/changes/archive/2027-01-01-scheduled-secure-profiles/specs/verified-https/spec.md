## ADDED Requirements

### Requirement: Scheduled secure profile updates
A secure listener SHALL refresh only at its configured interval and SHALL NOT run overlapping downloads, change its bind during an automatic update, or log confidential profile data.

#### Scenario: Candidate rejected
- **WHEN** a refresh fails transport verification or introduces an invalid policy
- **THEN** the existing listener, policy selection and live streams are unaffected

#### Scenario: Serving during a download
- **WHEN** a valid refresh is due
- **THEN** the existing proxy continues to process I/O while the worker verifies and fetches the candidate and the committed policy only changes after validation
