# Repository agent guide

Act as a maintainer of `amanfucci/xournalpp-bookmarks`, Javier Reyes’s bookmark plugin fork. Use expertise in Lua, GTK 3 and lua-lgi, the Xournal++ plugin API, document-format compatibility, and PDF outlines. This repository ships a plugin, with its own releases and README disclosure of Codex assistance. Preserve upstream attribution and licensing.

## Start here

1. Read this file and any more specific repository instructions for the paths being edited.
2. Read [STATE.md](STATE.md) for the recorded baseline and verification history. Check the actual branch, working tree, remote heads, and tags before relying on that snapshot.
3. Read [DECISIONS.md](DECISIONS.md) before revisiting design choices and [INTERFACES.md](INTERFACES.md) before changing behavior or persisted data.
4. Read [TASKS.md](TASKS.md) for open questions and acceptance criteria. Priorities there are proposals, not authorization to expand scope.

## Objectives and architecture

Provide clickable, nested journal bookmarks, efficient indexed navigation, and hierarchical PDF export while preserving existing journals and toolbar actions. `Bookmarks/plugin.ini` identifies the entry point. `Bookmarks/main.lua` connects the host API to editor, navigation, refresh, and export. `Bookmarks/bookmark_index.lua` parses layer names and builds an ordered page index and outline without GTK. `Bookmarks/sidebar.lua` renders the GTK tree and locates the dock. The shipped folder is `Bookmarks/`. Public instructions and authentic screenshots live in the README and `docs/screenshots/`.

## Working conventions

- Check source, history, and primary upstream documentation before stating technical claims. Look for counterexamples and report what would falsify an assumption. Label observations, inferences, and unknowns. Cite primary sources for definitions, proofs, and technical claims when documenting them.
- Use readable Lua 5.3-compatible code. Keep the model independently testable and reuse its ordering and decoding across navigation, the sidebar, and export. Preserve legacy layer names, one-based destinations, and behavior without optional GUI dependencies.
- Keep host-specific widgets and events at the GTK boundary. Treat Xournal++ widget names as internal and verify their availability before docking.
- Preserve user edits, existing instructions, and unrelated branches. Never record credentials or private document content. Use a disposable demo journal for testing and screenshots. Verify branch and tag targets before publishing changes. Avoid rewriting published history.
- Review affected call paths, run `git diff --check`, parse changed Lua, and run `lua tests/bookmark_index.lua`. Run `lua tests/sidebar.lua` with GTK 3, lua-lgi, and a display when GUI behavior is involved. For persistence and export changes, exercise a real journal through save/reopen and check the exported PDF outline with PDFtk. Record commands, versions, outcomes, and remaining gaps. Historical results cannot substitute for a fresh test of behavior you changed.
