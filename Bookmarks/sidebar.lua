local Sidebar = {}
Sidebar.__index = Sidebar
local title = "Page Outline"

local function findDock(widget, Gtk)
  if not Gtk.Container:is_type_of(widget) then return end
  if widget:get_name() == "mainContainerBox" and Gtk.Box:is_type_of(widget) then
    for position, child in ipairs(widget:get_children()) do
      if Gtk.Buildable.get_name(child) == "mainContentContainer" then
        return widget, position
      end
    end
  end
  for _, child in ipairs(widget:get_children()) do
    local box, position = findDock(child, Gtk)
    if box then return box, position end
  end
end

function Sidebar.new(lgi, Gtk, actions, allowWindow)
  local window, dock, position
  for _, candidate in ipairs(Gtk.Window.list_toplevels()) do
    dock, position = findDock(candidate, Gtk)
    if dock then
      window = candidate
      break
    end
  end
  if not dock and not allowWindow then return end

  local store = Gtk.TreeStore.new {lgi.GObject.Type.STRING, lgi.GObject.Type.UINT, lgi.GObject.Type.STRING}
  local tree = Gtk.TreeView {
    model = store, activate_on_single_click = true, search_column = 0,
    Gtk.TreeViewColumn {
      title = "Name", expand = true,
      {Gtk.CellRendererText {ellipsize = lgi.Pango.EllipsizeMode.END}, {text = 1}},
    },
    Gtk.TreeViewColumn {title = "Page", {Gtk.CellRendererText {xalign = 1}, {text = 2}}},
  }
  local body = Gtk.Box {orientation = "VERTICAL", spacing = 6, margin = 6, width_request = 240}
  body:pack_start(Gtk.Label {label = title, xalign = 0}, false, false, 0)
  local scroll = Gtk.ScrolledWindow {shadow_type = "IN", hscrollbar_policy = "NEVER"}
  scroll:add(tree)
  body:pack_start(scroll, true, true, 0)
  local empty = Gtk.Label {label = "No bookmarks", no_show_all = true}
  body:pack_start(empty, false, false, 0)

  local buttons = Gtk.Box {spacing = 4, homogeneous = true}
  local function button(label, callback)
    local widget = Gtk.Button {label = label}
    widget.on_clicked = callback
    buttons:pack_start(widget, true, true, 0)
    return widget
  end
  button("Add", function() actions.add() end)
  local edit = button("Edit", function() actions.edit() end)
  local delete = button("Delete", function() actions.delete() end)
  body:pack_start(buttons, false, false, 0)

  local self = setmetatable({
    tree = tree, store = store, body = body, nodes = {}, collapsed = {},
    empty = empty, edit = edit, delete = delete,
  }, Sidebar)

  function tree.on_row_activated(_, path)
    local iter = store:get_iter(path)
    if iter then actions.jump(self.nodes[store[iter][3]]) end
  end
  function tree.on_row_expanded(_, iter)
    if not self.rendering then self.collapsed[store[iter][3]] = nil end
  end
  function tree.on_row_collapsed(_, iter)
    if not self.rendering then self.collapsed[store[iter][3]] = true end
  end
  local selection = tree:get_selection()
  function selection.on_changed()
    self:updateButtons()
  end

  if dock then
    dock:pack_start(body, false, true, 0)
    -- GtkBox binds reorder_child with a zero-based position.
    dock:reorder_child(body, position)
  else
    window = Gtk.Window {title = title, default_height = 480}
    window:add(body)
  end
  self.window = window
  self.floating = not dock
  body.on_destroy = actions.closed
  body:show_all()
  self:updateButtons()
  if self.floating then window:show() end
  return self
end

function Sidebar:selected()
  local _, iter = self.tree:get_selection():get_selected()
  return iter and self.nodes[self.store[iter][3]]
end

function Sidebar:updateButtons()
  local selected = self:selected()
  local editable = selected ~= nil and selected.entry ~= nil
  self.edit:set_sensitive(editable)
  self.delete:set_sensitive(editable)
end

function Sidebar:render(index)
  if self.revision == index.revision then return end
  self.revision = index.revision
  local selected = self:selected()
  local iters, collapse = {}, {}
  self.nodes = {}
  self.rendering = true
  self.store:clear()

  local function append(nodes, parent)
    for _, node in ipairs(nodes) do
      local title = node.title ~= "" and node.title or "(No name)"
      local iter = self.store:append(parent, {title, node.page, node.key})
      iters[node.key] = iter
      self.nodes[node.key] = node
      append(node.children, iter)
      if self.collapsed[node.key] then collapse[#collapse + 1] = iter end
    end
  end

  local outline = index:outline()
  append(outline)
  self.tree:expand_all()
  for _, iter in ipairs(collapse) do
    self.tree:collapse_row(self.store:get_path(iter))
  end
  for key in pairs(self.collapsed) do
    if not iters[key] then self.collapsed[key] = nil end
  end
  if selected and iters[selected.key] then
    self.tree:get_selection():select_iter(iters[selected.key])
  end
  self.empty:set_visible(#outline == 0)
  self.rendering = false
  self:updateButtons()
end

function Sidebar:focus()
  if self.floating then self.window:present() end
  self.tree:grab_focus()
end

return Sidebar
