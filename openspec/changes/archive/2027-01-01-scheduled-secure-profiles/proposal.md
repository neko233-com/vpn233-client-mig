## Why

A source declaring a refresh period can be inspected, but serving it currently fails rather than refreshing the profile.

## What Changes

- Apply scheduled updates to the secure CLI listener without pausing existing traffic for downloads.
- Use one bounded task, current certificate root and hostname checks, and keep the old profile if admission fails.
