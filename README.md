# Xournal++ Bookmarks

Add bookmarks to your Xournal++ journals and navigate them in a clickable, collapsible outline. Bookmark names and parent paths are stored in the journal’s layers, so bookmarks follow their pages when pages are reordered.

## Installation

1. Download **Source code (zip)** from the [latest release](https://github.com/amanfucci/xournalpp-bookmarks/releases/latest).
2. Extract the `Bookmarks` folder into your [Xournal++ plugins folder](https://xournalpp.github.io/guide/file-locations/).
3. Enable **Bookmarks** in the plugin manager and restart Xournal++.

The sidebar and bookmark editor require GTK 3 and `lua-lgi` built for the Lua version used by Xournal++. The dock was tested on Xournal++ 1.2.6 and 1.3.8 on Linux. On GTK 3 builds with a different window layout, **View Bookmarks** opens the same outline in a separate window. The no-dialog toolbar action and Previous/Next commands are available without `lua-lgi`.

PDF export requires [PDFtk](https://www.pdflabs.com/tools/pdftk-server/) on your `PATH`. Some Linux distributions package it as `pdftk-java`.

## Using the sidebar

- Click a row to jump to its page. Use the arrow beside a section to expand or collapse its children.
- Click **Add**, give the bookmark a name, and choose a page. Leave **Parent path** blank for a top-level bookmark. For a nested bookmark, enter a path such as `Chapter 1 / Methods`. Slashes in **Name** are treated as part of the title.
- If a path component matches a bookmark in that section, the bookmark acts as the parent. Otherwise, the plugin creates a section that jumps to its first descendant's page.
- Use **Edit** to change one bookmark's title, parent path, or page. Its descendants keep their parent paths. Deleting a parent bookmark leaves the section in place while it still has descendants.
- Use **Export to PDF with Bookmarks** to include the outline and its page destinations in the PDF.

Existing flat bookmarks appear at the top level, including titles containing slashes. The sidebar refreshes immediately after plugin edits and checks for external page and layer edits about every two seconds while the document window is active.

## Tests

From the repository root, run `lua tests/bookmark_index.lua` with Lua 5.3 or later. Run `lua tests/sidebar.lua` with GTK 3, `lua-lgi`, and a display such as Xvfb.

## Notes

- Save the journal after changing bookmarks. Leave bookmark layers empty so they serve only as navigation markers.
- If an older Windows installation lacks `lua-lgi`, see [the Xournal++ discussion about installing it](https://github.com/xournalpp/xournalpp/discussions/4522#discussioncomment-8789465).
