# Page Outline for Xournal++

Keep a clickable table of contents beside your Xournal++ journal. Group bookmarks into chapters and sections, jump directly to their pages, and export the same outline to PDF.

![Xournal++ with a seven-page Field Notes journal and the Bookmarks sidebar. Measurements contains Sample sites, which contains North entrance. Page 6 is selected.](docs/screenshots/bookmarks-sidebar.png)

*In the earlier Bookmarks interface, the sidebar shows three levels of bookmarks beside the journal. Selecting **North entrance** opens page 6.*

## About this fork

This is a divergent fork of Javier Reyes’s [xournalpp-bookmarks](https://github.com/jereyes4/xournalpp-bookmarks), with its own releases. The original plugin introduced layer-based bookmarks, toolbar navigation, a bookmark manager, and PDF export. This fork keeps that storage model for existing bookmarks and adds a docked outline, nested bookmarks, and indexed navigation. [Original README](https://github.com/jereyes4/xournalpp-bookmarks/blob/main/README.md) · [Fork changes in v0.2.0](https://github.com/amanfucci/xournalpp-bookmarks/commit/ef1fc5e73e7bc75fed55a8d92c22961eb9822dba)

The fork used the name Xournal++ Bookmarks through release v0.2.1. Existing journal outlines and toolbar configurations work with Page Outline.

### AI disclosure

OpenAI Codex was used to design and implement the v0.2.0 fork changes, write tests, run verification, and draft this README. The maintainer chose the new name **Page Outline for Xournal++**, and Codex updated the interface labels and documentation. The screenshots show the earlier Bookmarks interface running in Xournal++ 1.3.8 on Linux with a sample journal created for the documentation.

## What changed in v0.2.0

| Area | Behavior in this fork |
| --- | --- |
| Sidebar | A docked bookmark outline opens with the plugin on supported GTK 3 layouts. Click an entry to jump or use its disclosure arrow to expand and collapse children. |
| Nested bookmarks | **Parent path** groups bookmarks into chapters and sections. **Add**, **Edit**, and **Delete** are available from the sidebar. |
| Page navigation | **Previous Bookmark** and **Next Bookmark** use an ordered index of bookmarked pages and wrap at either end of the journal. Multiple bookmarks on the same page share one navigation stop. |
| Refresh | Plugin edits refresh the outline immediately. The dock checks for page and layer changes about every two seconds while the document window is active and rebuilds the tree when bookmark rows change. |
| PDF export | The exported PDF includes the outline hierarchy, page destinations, and Unicode titles. |
| Existing journals | Older flat bookmarks still open as top-level entries, including names with literal slashes. The existing toolbar commands remain available. |

[v0.2.0 feature release notes](https://github.com/amanfucci/xournalpp-bookmarks/releases/tag/v0.2.0)

Version 0.2.1 packages the updated installation and usage guide with the same bookmark behavior. [v0.2.1 release](https://github.com/amanfucci/xournalpp-bookmarks/releases/tag/v0.2.1)

## Installation

1. Download **Source code (zip)** for your preferred version. For a development checkout, use its `Bookmarks` folder directly. [Releases](https://github.com/amanfucci/xournalpp-bookmarks/releases)
2. Extract the archive and copy its `Bookmarks` folder into your Xournal++ plugins directory. The resulting path should end in `plugins/Bookmarks/plugin.ini`. [Xournal++ plugin locations](https://xournalpp.github.io/guide/plugins/plugins/)
3. Enable **Bookmarks** in the Xournal++ plugin manager and restart Xournal++. The manager uses the install folder as the entry name. The updated description identifies the plugin as **Page Outline for Xournal++**.

The sidebar and editor require GTK 3 and `lua-lgi` built for the Lua version used by Xournal++. The dock was tested on Xournal++ 1.2.6 and 1.3.8 on Linux. On other GTK 3 window layouts, open the outline from the plugin menu with **View Page Outline** (**View Bookmarks** in v0.2.1). The **New Bookmark (No dialog)**, **Previous Bookmark**, and **Next Bookmark** commands can run without `lua-lgi`. [Installing lua-lgi on older Windows builds](https://github.com/xournalpp/xournalpp/discussions/4522#discussioncomment-8789465)

For PDF export, install PDFtk and make sure `pdftk` is available on your `PATH`. Some Linux distributions package it as `pdftk-java`. [PDFtk documentation](https://www.pdflabs.com/docs/pdftk-man-page/)

## Create and organize bookmarks

1. Click **Add** in the sidebar and choose the destination **Page**.
2. Enter the bookmark’s **Name**.
3. Enter a **Parent path** such as `Measurements / Sample sites`. Leave the field blank for a top-level bookmark.
4. Click **Save**, then save the journal to keep the bookmark in its `.xopp` file.

![The New bookmark dialog with Page 6, Name Platform observations, and Parent path Measurements / Sample sites.](docs/screenshots/new-nested-bookmark.png)

*The slash in **Parent path** separates sections. A slash in **Name** is part of the bookmark title.*

A path component can refer to an existing bookmark in the same section. If a section has no matching bookmark, the plugin creates a section heading that jumps to its first descendant’s page. Select an actual bookmark row to enable **Edit** and **Delete**. Editing a bookmark changes only that entry. Descendants keep their stored paths, so deleting a parent bookmark leaves its section available while it still contains descendants.

## Navigate and export

- Click a row to jump directly to its page. Use its disclosure arrow to show or hide descendants.
- Use **Previous Bookmark** or **Next Bookmark** to move between bookmarked pages in journal order.
- Run **Export to PDF with Bookmarks** from the plugin menu to include the outline in the PDF. Open the PDF’s bookmarks or outline panel to navigate it.

## Storage and compatibility

Bookmarks are stored in the names of layers inside the journal. They travel with their pages when pages are reordered and reopen with the journal after saving. Keep the bookmark layers empty. Existing flat bookmark layers use the `Bookmark::` prefix. Nested entries use a separate `BookmarkPath::` encoding that older plugin versions may skip.

The page index speeds up destination lookup and lets the sidebar reuse its tree when bookmark rows stay the same. Xournal++ still supplies a full document snapshot for each check. [Xournal++ Lua API](https://github.com/xournalpp/xournalpp/blob/v1.3.8/plugins/luapi_application.def.lua) · [Bookmark index implementation](Bookmarks/bookmark_index.lua)

## Tests

Run these commands from the repository root with Lua 5.3 or later. The sidebar test requires GTK 3, `lua-lgi`, and a display such as Xvfb.

```sh
lua tests/bookmark_index.lua
lua tests/sidebar.lua
```

The test files cover legacy layer names, nested sections, page ordering, wraparound navigation, row activation, and preservation of collapsed sections. Application smoke tests on Linux also exercised bookmark creation and editing, page insertion and undo, journal reopening, and PDF outline export. [Index tests](tests/bookmark_index.lua) · [Sidebar tests](tests/sidebar.lua)

## License

This fork carries the upstream license. See [LICENSE](LICENSE).
