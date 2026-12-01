local Index = require("bookmark_index")
local Sidebar = require("sidebar")

local index = Index.new()
local lgi, Gtk, sidebar, refreshTimer
local windows = package.config:sub(1, 1) == "\\"

local function loadGtk()
  if Gtk then return true end
  local ok, library, gtk = pcall(function()
    local library = require("lgi")
    return library, library.require("Gtk", "3.0")
  end)
  if ok then lgi, Gtk = library, gtk end
  return ok
end

local function refresh()
  local structure = app.getDocumentStructure()
  index:update(structure)
  if sidebar then sidebar:render(index) end
  return structure
end

local function jump(page)
  app.setCurrentPage(page)
  app.scrollToPage(page)
end

local function addLayer(structure, page, title, parents)
  local layer = structure.pages[page].currentLayer
  app.setCurrentPage(page)
  app.layerAction("ACTION_NEW_LAYER")
  app.setCurrentLayerName(Index.layerName(title, parents))
  app.setLayerVisibility(false)
  app.setCurrentLayer(layer)
end

local function deleteLayer(structure, entry)
  local page = structure.pages[entry.page]
  local selected = page.currentLayer
  app.setCurrentPage(entry.page)
  app.setCurrentLayer(entry.layer)
  app.layerAction("ACTION_DELETE_LAYER")
  if selected > entry.layer then selected = selected - 1 end
  app.setCurrentLayer(math.min(selected, #page.layers - 1))
end

local function message(text)
  app.msgbox(text, {"OK"})
end

local function bookmarkDialog(title, defaultPage, pageCount, entry, choosePage)
  local props = {title = title, modal = true, resizable = false}
  if sidebar then props.transient_for = sidebar.window end
  local dialog = Gtk.Dialog(props)
  dialog:add_button("Cancel", Gtk.ResponseType.CANCEL)
  dialog:add_button("Save", Gtk.ResponseType.OK)
  dialog:set_default_response(Gtk.ResponseType.OK)

  local grid = Gtk.Grid {margin = 12, row_spacing = 8, column_spacing = 12}
  local function addField(label, widget, row)
    grid:attach(Gtk.Label {label = label, xalign = 0}, 0, row, 1, 1)
    grid:attach(widget, 1, row, 1, 1)
  end
  local page = Gtk.SpinButton.new_with_range(1, math.max(1, pageCount), 1)
  page:set_value(defaultPage)
  local name = Gtk.Entry {text = entry and entry.title or "", activates_default = true, width_chars = 32}
  local section = Gtk.Entry {
    text = entry and table.concat(entry.parents, " / ") or "",
    placeholder_text = "e.g. Chapter / Section", activates_default = true,
  }
  if choosePage then addField("Page", page, 0) end
  addField("Name", name, 1)
  addField("Parent path", section, 2)
  local errorLabel = Gtk.Label {label = "Enter up to 31 nonempty sections separated by /.", xalign = 0}
  errorLabel:get_style_context():add_class("error")
  grid:attach(errorLabel, 0, 3, 2, 1)
  dialog:get_content_area():add(grid)
  grid:show_all()
  errorLabel:hide()
  name:grab_focus()

  while dialog:run() == Gtk.ResponseType.OK do
    local parents = Index.parseSection(section:get_text())
    if parents then
      local newPage, newName = page:get_value_as_int(), name:get_text()
      dialog:destroy()
      return newPage, newName, parents
    end
    errorLabel:show()
    section:grab_focus()
  end
  dialog:destroy()
end

local function addBookmark(choosePage)
  local structure = app.getDocumentStructure()
  local page = structure.currentPage
  if not structure.pages[page] then return end
  local target, title, parents = bookmarkDialog("New bookmark", page, #structure.pages, nil, choosePage)
  if target then
    addLayer(structure, target, title, parents)
    refresh()
  end
end

local function currentSelection()
  local selected = sidebar:selected()
  local revision = index.revision
  local structure = refresh()
  if index.revision == revision and selected then return structure, selected.entry end
end

local actions = {
  add = function() addBookmark(true) end,
  jump = function(node)
    local revision = index.revision
    refresh()
    if node and revision == index.revision then jump(node.page) end
  end,
  edit = function()
    local structure, entry = currentSelection()
    if not entry then return end
    local page, title, parents = bookmarkDialog("Edit bookmark", entry.page, #structure.pages, entry, true)
    if not page then return end
    if entry.page == page then
      app.setCurrentPage(page)
      app.setCurrentLayer(entry.layer)
      app.setCurrentLayerName(Index.layerName(title, parents))
      app.setCurrentLayer(structure.pages[page].currentLayer)
    else
      -- Create the destination first so the original survives if creation fails.
      addLayer(structure, page, title, parents)
      deleteLayer(structure, entry)
      jump(page)
    end
    refresh()
  end,
  delete = function()
    local structure, entry = currentSelection()
    if not entry then return end
    deleteLayer(structure, entry)
    refresh()
  end,
  closed = function()
    sidebar = nil
    if refreshTimer then
      lgi.GLib.source_remove(refreshTimer)
      refreshTimer = nil
    end
  end,
}

local function openSidebar(allowWindow)
  if sidebar or not loadGtk() then return sidebar end
  sidebar = Sidebar.new(lgi, Gtk, actions, allowWindow)
  if sidebar then
    refresh()
    -- The host exposes a snapshot but no document/layer change notifications to Lua.
    refreshTimer = lgi.GLib.timeout_add(lgi.GLib.PRIORITY_DEFAULT, 2000, function()
      if sidebar.body:get_mapped() and (sidebar.floating or sidebar.window.is_active) then refresh() end
      return true
    end)
  end
  return sidebar
end

function initUi()
  app.registerUi({menu="Previous Bookmark", toolbarId="CUSTOM_PREVIOUS_BOOKMARK", callback="search_bookmark", mode=-1, iconName="go-previous"})
  app.registerUi({menu="New Bookmark", toolbarId="CUSTOM_NEW_BOOKMARK", callback="dialog_new_bookmark", iconName="bookmark-new-symbolic"})
  app.registerUi({menu="New Bookmark (No dialog)", toolbarId="CUSTOM_NEW_BOOKMARK_NO_DIALOG", callback="new_bookmark", iconName="bookmark-new-symbolic"})
  app.registerUi({menu="Next Bookmark", toolbarId="CUSTOM_NEXT_BOOKMARK", callback="search_bookmark", mode=1, iconName="go-next"})
  app.registerUi({menu="View Bookmarks", toolbarId="CUSTOM_VIEW_BOOKMARKS", callback="view_bookmarks", iconName="user-bookmarks-symbolic"})
  app.registerUi({menu="Export to PDF with Bookmarks", toolbarId="CUSTOM_EXPORT_WITH_BOOKMARKS", callback="export", iconName="xopp-document-export-pdf"})

  if loadGtk() then
    lgi.GLib.idle_add(lgi.GLib.PRIORITY_DEFAULT_IDLE, function()
      openSidebar(false)
      return false
    end)
  end
end

function new_bookmark(name)
  local structure = app.getDocumentStructure()
  if not structure.pages[structure.currentPage] then return end
  addLayer(structure, structure.currentPage, type(name) == "string" and name or "")
  if sidebar then refresh() end
end

function dialog_new_bookmark()
  if loadGtk() then addBookmark(false) else new_bookmark() end
end

function search_bookmark(direction)
  local structure = refresh()
  local page = index:adjacentPage(structure.currentPage, direction)
  if page then jump(page) else message("No bookmark found.") end
end

function view_bookmarks()
  if not loadGtk() then
    message("The Bookmarks sidebar requires lua-lgi and GTK 3.")
    return
  end
  if sidebar then refresh() end
  openSidebar(true):focus()
end

local function quote(path)
  if windows then
    if path:find('[%%"!\r\n]') then return nil end
    return '"' .. path .. '"'
  end
  return "'" .. path:gsub("'", "'\\''") .. "'"
end

local function writeOutline(file, nodes, level)
  for _, node in ipairs(nodes) do
    local title = node.title:gsub("[\r\n]+", " ")
    assert(file:write("BookmarkBegin\n", "BookmarkTitle: ", title, "\n",
      "BookmarkLevel: ", level, "\n", "BookmarkPageNumber: ", node.page, "\n"))
    writeOutline(file, node.children, level + 1)
  end
end

function export()
  if not os.execute("pdftk --version") then
    message("pdftk is required to export bookmarks.")
    return
  end
  local structure = app.getDocumentStructure()
  local name = (structure.xoppFilename or ""):match("[^/\\]+$") or "Untitled"
  local defaultName = name:match("(.+)%.[^.]+$") or name
  local path = app.saveAs(defaultName .. "_export.pdf")
  if not path or path == "" then return end
  -- Gtk may return a directory plus a filename; pass paths as single shell arguments.
  local quotedPath = quote(path)
  if not quotedPath then
    message("Choose a PDF filename and directory without %, !, or double quotes.")
    return
  end

  refresh()
  local tempData = os.tmpname()
  if windows then
    local tempDir = os.getenv("TEMP") or os.getenv("TMP") or "."
    tempData = tempDir .. "\\" .. tempData:match("[^\\/]+$")
  end
  local tempPdf = tempData .. ".pdf"
  local quotedData, quotedPdf = quote(tempData), quote(tempPdf)
  if not quotedData or not quotedPdf then
    os.remove(tempData)
    message("pdftk cannot use the current temporary directory path.")
    return
  end

  local metadata
  local ok, err = pcall(function()
    app.export({outputFile = tempPdf})
    assert(os.execute("pdftk " .. quotedPdf .. " dump_data_utf8 output " .. quotedData), "Could not read the exported PDF.")
    metadata = assert(io.open(tempData, "a"))
    assert(metadata:write("\n"))
    writeOutline(metadata, index:outline(), 1)
    assert(metadata:close())
    metadata = nil
    assert(os.execute("pdftk " .. quotedPdf .. " update_info_utf8 " .. quotedData .. " output " .. quotedPath),
      "Could not write the bookmarked PDF.")
  end)
  if metadata then metadata:close() end
  os.remove(tempData)
  os.remove(tempPdf)
  if not ok then
    print(err)
    message("Export with bookmarks failed. Check that the destination is writable and pdftk is installed.")
  end
end
