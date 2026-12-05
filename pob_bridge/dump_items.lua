-- Dump equipped items (slot -> PoB raw text) of a build as JSON.
-- Usage (cwd = PathOfBuilding/src): luajit dump_items.lua <build.xml> <out.json>
local XMLPATH, OUT = assert(arg[1]), assert(arg[2])
local here = debug.getinfo(1, "S").source:sub(2):match("(.*/)") or "./"
dofile(here .. "pob_env.lua")
local dkjson = require("dkjson")
local f = assert(io.open(XMLPATH, "r")); local x = f:read("*a"); f:close()
loadBuildFromXML(x, "imported")
local it = build.itemsTab
local res = {}
for _, slot in ipairs(it.orderedSlots) do
  local item = it.items[slot.selItemId]
  if item and not slot.nodeId and not slot.slotName:find("Swap") and not slot.slotName:find("Abyssal") then
    res[slot.slotName] = { name = item.name, raw = item.raw, rarity = item.rarity, type = item.type }
  end
end
local o = assert(io.open(OUT, "w")); o:write(dkjson.encode(res, { indent = true })); o:close()
