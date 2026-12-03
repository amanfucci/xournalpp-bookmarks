# Design decisions

| Decision | Evidence and trade-off |
| --- | --- |
| Keep bookmarks inside journal layer names. | The original plugin uses this mechanism. Flat names retain their meaning and entries move with the owning page. A sidecar was not chosen because it would need its own persistence and page association. |
| Store parent paths in a separate, byte-length-prefixed format. | Legacy titles may contain literal slashes. Reinterpreting slashes in old names would change their meaning. Sections can exist without explicit parent bookmarks, and editing one bookmark does not rewrite other layer names. Older plugin versions may omit the nested format. |
| Dock in recognized GTK 3 layouts and retain a separate-window fallback. | The public Lua API has no supported custom dock registration. The code discovers the host's internal layout with GTK and uses an existing box. Verify against host versions before changing the lookup. |
| Use one model for page lookup and outline generation. | Ordering and decoding then agree between navigation, GTK, and PDF export. The index searches distinct bookmarked pages with binary search. The host still returns the complete document, so periodically refresh while the panel is in use, refresh on actions, and reuse the tree when bookmark rows are unchanged. |
| Keep PDFtk and use its UTF-8 metadata commands. | The fork already depends on PDFtk for PDF outlines. UTF-8 metadata carries titles and explicit levels. Real exports verified page destinations and hierarchy. |
| Install from GitHub's generated source archive. | Standalone ZIP uploads returned HTTP 401. The generated archive was tested and contains the same plugin files. No authentication cause was established. |

The shipped implementation is evidence for these choices. Alternatives described above are design comparisons, not claims that separate implementations were built or benchmarked. [Feature commit](https://github.com/amanfucci/xournalpp-bookmarks/commit/ef1fc5e73e7bc75fed55a8d92c22961eb9822dba) · [PDFtk manual](https://www.pdflabs.com/docs/pdftk-man-page/)
