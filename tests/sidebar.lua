package.path = "Bookmarks/?.lua;" .. package.path
local Index = require("bookmark_index")
local Sidebar = require("sidebar")
local lgi = require("lgi")
local Gtk = lgi.require("Gtk", "3.0")

local builder = Gtk.Builder()
assert(builder:add_from_string([[
<interface>
  <object class="GtkWindow" id="window">
    <child>
      <object class="GtkBox" id="mainContainerBox">
        <property name="name">mainContainerBox</property>
        <child><object class="GtkBox" id="mainContentContainer"/></child>
        <child><object class="GtkBox" id="toolbar"/></child>
      </object>
    </child>
  </object>
</interface>
]]))
local ui = builder.objects
ui.window:show_all()

local jumped, closed
local panel = assert(Sidebar.new(lgi, Gtk, {
  add = function() end,
  edit = function() end,
  delete = function() end,
  jump = function(node) jumped = node.page end,
  closed = function() closed = true end,
}, false))
assert(not panel.floating)
assert(ui.mainContainerBox:get_children()[2] == panel.body)
assert(panel.tree:get_activate_on_single_click())

local index = Index.new()
local structure = {pages = {
  {layers = {{name = Index.layerName("First", {"Chapter"})}}},
  {layers = {{name = Index.layerName("Second", {"Chapter"})}}},
}}
index:update(structure)
panel:render(index)

local chapter = Gtk.TreePath.new_from_string("0")
local second = Gtk.TreePath.new_from_string("0:1")
assert(panel.tree:row_expanded(chapter))
panel.tree:row_activated(second, panel.tree:get_column(0))
assert(jumped == 2)

local selection = panel.tree:get_selection()
selection:select_path(chapter)
assert(not panel.edit.sensitive and not panel.delete.sensitive)
selection:select_path(second)
assert(panel.edit.sensitive and panel.delete.sensitive)
panel.tree:collapse_row(chapter)
assert(not panel.tree:row_expanded(chapter))

structure.pages[2].layers[2] = {name = "Bookmark::Epilogue"}
index:update(structure)
panel:render(index)
assert(not panel.tree:row_expanded(chapter))
assert(panel.store:get_iter(Gtk.TreePath.new_from_string("1")))

index:update({pages = {}})
panel:render(index)
assert(panel.empty.visible and not panel.edit.sensitive)
ui.window:destroy()
assert(closed)
print("bookmark sidebar tests passed")
