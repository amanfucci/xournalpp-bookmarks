# Pending work and open questions

The v0.2.0 feature work is complete within the tested Linux scope. The items below are proposed follow-ups. No owner, deadline, or broader platform promise has been established.

| Priority | Status and question | Acceptance criteria |
| --- | --- | --- |
| P1 | Verification gap. Does the dock and editor work on Windows and macOS with matching Lua and lua-lgi builds? | Record OS, host, Lua and GTK versions. Verify startup, create and edit, page jump, save/reopen, and PDF export. Document platform-specific failures or unsupported layouts with reproduction steps. |
| P2 | Verification gap. How much does indexing help when native snapshot and rendering time are counted? | Compare upstream and fork on matched sparse and dense journals. Report end-to-end navigation and refresh separately from Lua lookup, along with versions, document sizes, and repeatable commands. |
| P2 | Compatibility question. Can a future host build offer a stable docking or change-notification API? | Check official API and test the target version. Confirm automatic docking or the explicit fallback on GTK 3. Treat GTK 4 support as unverified until separately tested. |
| P3 | Optional delivery follow-up. Can an authorized client upload a standalone ZIP? | Keep the source archive install path usable. If an asset is requested, verify remote upload, download, and byte integrity. Report any service error with sensitive data redacted. |

New work should distinguish reproduced defects from code-review hypotheses and add narrowly scoped regression checks where useful.
