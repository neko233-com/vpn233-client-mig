## Decisions

Use three repository-local packages, each named WangGUI-<purpose> with an explicit manifest. Controls and Window depend only on Canvas. No networking, profile parsing or client copy in any library. The host owns the event loop and business state. An independent sample exercises the same public interfaces. Validate source, WBC and native behavior in Kiri plus actual frame commits on Windows.
