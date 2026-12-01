local flatPrefix = "Bookmark::"
local nestedPrefix = "BookmarkPath::"
local bookmarkInitial = flatPrefix:byte(1)

local Index = {}
Index.__index = Index

function Index.new()
  return setmetatable({entries = {}, pages = {}, revision = 0}, Index)
end

function Index.parseSection(text)
  local parts = {}
  text = text:match("^%s*(.-)%s*$")
  if text == "" then return parts end

  for part in (text .. "/"):gmatch("(.-)/") do
    part = part:match("^%s*(.-)%s*$")
    if part == "" then return nil end
    parts[#parts + 1] = part
  end
  -- Bound recursive rendering and export to a practical outline depth.
  if #parts > 31 then return nil end
  return parts
end

function Index.layerName(title, parents)
  if not parents or #parents == 0 then return flatPrefix .. title end
  local section = table.concat(parents, "/")
  return nestedPrefix .. #section .. ":" .. section .. title
end

local function decode(raw)
  if raw:sub(1, #flatPrefix) == flatPrefix then
    return raw:sub(#flatPrefix + 1), {}
  end
  local size, start = raw:match("^BookmarkPath::(%d+):()")
  size = tonumber(size)
  if not size or size > #raw - start + 1 then return nil end
  local parents = Index.parseSection(raw:sub(start, start + size - 1))
  if not parents or #parents == 0 then return nil end
  return raw:sub(start + size), parents
end

function Index:update(structure)
  local entries, changed = {}, false
  for page, data in ipairs(structure.pages) do
    -- Layer zero is the page background and cannot be a bookmark.
    for layer, info in ipairs(data.layers) do
      local raw = info.name
      if raw and raw:byte(1) == bookmarkInitial and
          (raw:sub(1, #flatPrefix) == flatPrefix or raw:sub(1, #nestedPrefix) == nestedPrefix) then
        local previous = self.entries[#entries + 1]
        if previous and previous.page == page and previous.layer == layer and previous.raw == raw then
          entries[#entries + 1] = previous
        else
          local title, parents = decode(raw)
          if title then
            entries[#entries + 1] = {page = page, layer = layer, raw = raw, title = title, parents = parents}
            changed = true
          end
        end
      end
    end
  end

  if not changed and #entries == #self.entries then return end

  local pages = {}
  for _, entry in ipairs(entries) do
    if pages[#pages] ~= entry.page then pages[#pages + 1] = entry.page end
  end
  self.entries, self.pages = entries, pages
  self.revision = self.revision + 1
  self.tree = nil
end

function Index:adjacentPage(current, direction)
  local pages = self.pages
  local low, high = 1, #pages + 1
  while low < high do
    local middle = (low + high) // 2
    if pages[middle] < current or (direction == 1 and pages[middle] == current) then
      low = middle + 1
    else
      high = middle
    end
  end
  if direction == 1 then return pages[low] or pages[1] end
  return pages[low - 1] or pages[#pages]
end

local function append(parent, title, page, entry)
  local siblings = parent.byTitle[title]
  if not siblings then
    siblings = {}
    parent.byTitle[title] = siblings
  end
  local path = parent.path .. #title .. ":" .. title
  local node = {
    title = title, page = page, entry = entry, children = {}, byTitle = {},
    path = path, key = path .. "#" .. (#siblings + 1),
  }
  siblings[#siblings + 1] = node
  parent.children[#parent.children + 1] = node
  return node
end

function Index:outline()
  if self.tree then return self.tree end

  local root = {children = {}, byTitle = {}, path = ""}
  for _, entry in ipairs(self.entries) do
    local parent = root
    for _, title in ipairs(entry.parents) do
      local siblings = parent.byTitle[title]
      parent = siblings and siblings[1] or append(parent, title, entry.page)
    end
    local siblings = parent.byTitle[entry.title]
    local first = siblings and siblings[1]
    if first and not first.entry then
      first.entry, first.page = entry, entry.page
    else
      append(parent, entry.title, entry.page, entry)
    end
  end
  self.tree = root.children
  return self.tree
end

return Index
