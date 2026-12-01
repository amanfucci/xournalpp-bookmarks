package.path = "Bookmarks/?.lua;" .. package.path
local Index = require("bookmark_index")

local function page(...)
  local layers = {[0] = {name = "Bookmark::Background"}}
  for _, name in ipairs({...}) do layers[#layers + 1] = {name = name} end
  return {layers = layers}
end

local function eq(actual, expected)
  assert(actual == expected, ("expected %s, got %s"):format(tostring(expected), tostring(actual)))
end

local index = Index.new()
local parents = assert(Index.parseSection("  Chapter / Résumé / Examples "))
eq(table.concat(parents, "/"), "Chapter/Résumé/Examples")
eq(Index.parseSection("Chapter // Examples"), nil)
eq(Index.parseSection("Chapter /"), nil)
local tooDeep = {}
for i = 1, 32 do tooDeep[i] = "x" end
eq(Index.parseSection(table.concat(tooDeep, "/")), nil)

local structure = {pages = {
  page("Layer", "Bookmark::A/B", Index.layerName("Tail / literal", parents)),
  page("BookmarkPath::100:broken"),
  page("Bookmark::Chapter", "Bookmark::Chapter", "Bookmark::"),
  page(Index.layerName("End", {"Chapter"})),
  page("Layer"),
}}
index:update(structure)
eq(#index.entries, 6)
eq(index.entries[2].title, "Tail / literal")
eq(index.entries[2].parents[2], "Résumé")
eq(index.entries[2].layer, 3)
eq(table.concat(index.pages, ","), "1,3,4")

local outline = index:outline()
eq(#outline, 4)
eq(outline[1].title, "A/B")
eq(outline[2].title, "Chapter")
eq(outline[2].page, 3)
eq(outline[2].children[1].page, 1)
eq(outline[2].children[1].children[1].children[1].title, "Tail / literal")
eq(outline[2].children[2].title, "End")
eq(outline[3].title, "Chapter")
assert(outline[2].key ~= outline[3].key)
eq(outline[4].title, "")

local revision = index.revision
structure.currentPage = 4
structure.pages[2].layers[1].name = "Renamed drawing layer"
index:update(structure)
eq(index.revision, revision)
eq(index:outline(), outline)

structure.pages[1], structure.pages[4] = structure.pages[4], structure.pages[1]
index:update(structure)
eq(index.revision, revision + 1)
eq(index.entries[1].title, "End")
eq(index.entries[1].page, 1)

structure.pages[3] = page("Layer")
index:update(structure)
outline = index:outline()
eq(outline[1].page, 1)
eq(outline[1].entry, nil)
eq(table.concat(index.pages, ","), "1,4")

math.randomseed(7351)
for _ = 1, 100 do
  local pages = {}
  local expected = {}
  for i = 1, math.random(1, 80) do
    local hasBookmark = math.random(1, 4) == 1
    pages[i] = page("Layer", hasBookmark and "Bookmark::" or "Layer")
    expected[i] = hasBookmark
  end
  index:update({pages = pages})
  for current = 1, #pages do
    for _, direction in ipairs({-1, 1}) do
      local nearest
      for offset = 1, #pages do
        local candidate = (current - 1 + direction * offset) % #pages + 1
        if expected[candidate] then
          nearest = candidate
          break
        end
      end
      eq(index:adjacentPage(current, direction), nearest)
    end
  end
end

index:update({pages = {page("Layer")}})
eq(index:adjacentPage(1, 1), nil)
eq(index:adjacentPage(1, -1), nil)
print("bookmark index tests passed")
