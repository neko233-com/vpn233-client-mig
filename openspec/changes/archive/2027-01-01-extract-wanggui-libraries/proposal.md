## Why

The first Wang desktop embeds rendering, interaction and application policy in one file. Other clients should be able to reuse its visual language without any network code.

## What Changes

- Extract local WangGUI-Canvas, WangGUI-Controls and WangGUI-Window libraries.
- Consume these packages in the desktop client and in an independent example. Keep interactive state and proxy decisions in VPN233.
- Extend offline Kiri validation and the native Windows smoke check.
