# State at handoff

## Repository and revisions

- Fork and only published branch at inspection time: [amanfucci/xournalpp-bookmarks, main](https://github.com/amanfucci/xournalpp-bookmarks/tree/main). This handoff is applied on top of documentation baseline `5e1eab423c97a3c2b1b1b1e8c3fe52c096c17629`. Use `git rev-parse HEAD` for the live revision.
- Upstream [jereyes4/xournalpp-bookmarks](https://github.com/jereyes4/xournalpp-bookmarks) advertised `980992219aad9c3d17cf4602845a936a55ea8473` on main during inspection. That commit is an ancestor of the fork baseline.
- [v0.2.0](https://github.com/amanfucci/xournalpp-bookmarks/releases/tag/v0.2.0) points at feature commit `ef1fc5e73e7bc75fed55a8d92c22961eb9822dba`. `2ee4a2c` updated installation instructions. `5e1eab4` added the divergence and AI-use disclosure, workflows, and two Linux Xournal++ screenshots.

## Completed and checked

- Shipped nested bookmarks, a permanent dock on recognized GTK 3 layouts, indexed wraparound navigation, and Unicode PDF outlines. Retained flat bookmark decoding and existing toolbar actions.
- Historical checks passed on Linux with Xournal++ 1.2.6 and 1.3.8. Smoke coverage included nested creation and navigation, edit/move/delete, page insertion and undo, journal reopening, and three PDF outline levels with Unicode titles. PDFtk confirmed titles, levels, and page numbers. QPDF checked syntax and stream encoding. The two repository Lua tests were also rerun during the README update.
- README and both screenshots were fetched from the published documentation commit and compared byte-for-byte. The release’s generated source archive contained the four verified plugin files.

## Outstanding limitations and verification gaps

- GitHub rejected standalone release asset uploads with HTTP 401 during v0.2.0 publication. The release exists and the GitHub-generated source ZIP is the supported download. The upload failure’s cause is unverified.
- Windows, macOS, and GTK 4 behavior are unverified. GTK 3 fallback uses a separate window when the plugin cannot identify a compatible dock. The dock uses an internal host widget name.
- Full host snapshots are still required for index refresh. Indexed lookup and unchanged-tree reuse do not establish end-to-end speedups across all documents. No open runtime defect was confirmed by the recorded smoke tests. See [TASKS.md](TASKS.md) for candidate verification work.

## Page Outline for Xournal++

The rebrand updates the manifest description, the outline menu entry, and the docked and floating outline titles. Install updates at `plugins/Bookmarks/plugin.ini` to preserve the plugin's enabled state in Xournal++ 1.3.8. The toolbar identifiers, callbacks, and journal layer formats support existing configurations and journals. Earlier screenshots and tagged releases use the Bookmarks name. [Xournal++ 1.3.8 plugin loader](https://github.com/xournalpp/xournalpp/blob/938bdb8de4d32f38f48dd7f6544886722157a848/src/core/plugin/PluginController.cpp#L63-L141)

Validated the rebrand branch with Lua 5.3.6, GTK 3.24.49, lua-lgi 0.9.2, and Xvfb on Linux. All Lua files parsed, both repository test scripts passed, and a GTK smoke check verified the updated title and menu label. Runtime coverage was limited to the test harness.
