# Interfaces and compatibility

## Host and dependencies

- [Xournal++](https://github.com/xournalpp/xournalpp) runs the Lua plugin. Keep the installation shape `plugins/Bookmarks/plugin.ini` and the manifest entry `main.lua`. The plugin manager uses the folder name and path for the entry and its enabled state. The manifest description carries the Page Outline for Xournal++ name. [Plugin guide](https://xournalpp.github.io/guide/plugins/plugins/) · [Xournal++ 1.3.8 plugin loader](https://github.com/xournalpp/xournalpp/blob/938bdb8de4d32f38f48dd7f6544886722157a848/src/core/plugin/PluginController.cpp#L63-L141)
- The host's global `app` supplies registration through `registerUi` in `initUi`, snapshots through `getDocumentStructure`, page selection and scrolling, layer actions and selection, the save chooser, and PDF export. Refer to the [v1.3.8 Lua API](https://github.com/xournalpp/xournalpp/blob/v1.3.8/plugins/luapi_application.def.lua) and check the target build. Preserve existing callback names and `CUSTOM_*` toolbar IDs defined in `Bookmarks/main.lua`.
- Lua 5.3 or later is used by the source and tests. The GUI needs GTK 3 and [lua-lgi](https://github.com/lgi-devs/lgi) built for the host's Lua. Basic bookmark creation and Previous/Next can run without it. Dock discovery looks for GTK `mainContainerBox` and its `mainContentContainer` child.
- Export requires `pdftk` on the process PATH. The fork also references the [original plugin repository](https://github.com/jereyes4/xournalpp-bookmarks) for lineage. It is not a runtime dependency.

## Document input and model output

- The index reads the host snapshot's ordered `pages` and each page's `layers` and `name`. Page numbers and drawing layer indices are one-based. Layer zero is the background and excluded. Mutations also use `currentPage` and the target page's `currentLayer`. The export filename suggestion uses `xoppFilename`.
- Flat storage is `Bookmark::<title>`. The title can be empty or contain literal slashes. Nested storage is `BookmarkPath::<byte-count>:<parents><title>`. The byte count describes only the slash-joined parent path, in UTF-8 bytes. For example, `BookmarkPath::7:ChapterMethods` encodes parent `Chapter` and title `Methods`.
- The editor trims whitespace around parent path components and rejects empty components and paths with more than 31 parents. Blank paths create flat entries. Invalid nested layer records are skipped. The index tracks ordered entries and unique bookmarked pages. Directions `-1` and `1` select the previous and next bookmarked page with wraparound and return nil when there are no bookmarks.
- Outline nodes include a title, page, children, stable row key, and an optional actual bookmark entry. A generated section points to its first descendant until a matching bookmark supplies a destination. Duplicate names remain separate entries, and nesting resolves to the first same-title sibling in that section.

## PDF output

The host exports a temporary PDF, then PDFtk reads metadata with `dump_data_utf8`. The plugin appends preorder records containing `BookmarkBegin`, `BookmarkTitle`, `BookmarkLevel` (root level 1), and `BookmarkPageNumber` (one-based). It writes the requested destination with `update_info_utf8`. Title line breaks are normalized to spaces for this format. Windows shell quoting rejects paths containing percent signs, exclamation marks, double quotes, or line breaks. Windows behavior remains unverified. [PDFtk manual](https://www.pdflabs.com/docs/pdftk-man-page/)
