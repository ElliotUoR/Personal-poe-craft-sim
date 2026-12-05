-- For each slot in a donor item dump, equip the donor's item in the target build (one slot at a time)
-- and report DPS / EHP / life / resist / attribute changes. Two-handed and off-hand handling is left to PoB.
-- Usage (cwd = PathOfBuilding/src): luajit swap_each_slot.lua <target.xml> <donor_items.json>
local XMLPATH, DONOR = assert(arg[1]), assert(arg[2])
local here = debug.getinfo(1, "S").source:sub(2):match("(.*/)") or "./"
dofile(here .. "pob_env.lua")
local dkjson = require("dkjson")
local f = assert(io.open(XMLPATH, "r")); local x = f:read("*a"); f:close()
f = assert(io.open(DONOR, "r")); local donor = dkjson.decode(f:read("*a")); f:close()
loadBuildFromXML(x, "imported")
local it, cs = build.itemsTab, build.calcsTab
local function snap()
  cs:BuildOutput(); local o = cs.mainOutput
  return { dps = o.TotalDPS or 0, ehp = o.TotalEHP or 0, life = o.Life or 0, es = o.EnergyShield or 0,
    res = { o.FireResist, o.ColdResist, o.LightningResist, o.ChaosResist }, mana = o.ManaUnreserved or 0,
    str = o.Str, dex = o.Dex, int = o.Int, ms = o.EffectiveMovementSpeedMod or 0 }
end
local base = snap()
print(string.format("BASE\t%.0f\t%.0f", base.dps, base.ehp))
local order = { "Weapon 1", "Weapon 2", "Helmet", "Body Armour", "Gloves", "Boots", "Amulet", "Ring 1", "Ring 2", "Ring 3", "Belt",
  "Flask 1", "Flask 2", "Flask 3", "Flask 4", "Flask 5" }
for _, slotName in ipairs(order) do
  local d = donor[slotName]
  local slot = it.slots[slotName]
  if d and slot then
    local orig = slot.selItemId
    local cur = it.items[orig]
    local item = new("Item"):Item(d.raw)
    it:AddItem(item, true)
    slot:SetSelItemId(item.id); it:PopulateSlots()
    local s = snap()
    local warn = {}
    for i, n in ipairs({ "fire", "cold", "light", "chaos" }) do
      if (s.res[i] or 0) < (base.res[i] or 0) and (s.res[i] or 0) < 75 then warn[#warn + 1] = n .. " res " .. tostring(s.res[i]) end
    end
    print(string.format("SWAP\t%s\t%s\t%s\t%+.1f\t%+.1f\t%+d\t%+d\t%+d\t%s", slotName, cur and cur.name or "(empty)", d.name,
      (s.dps / base.dps - 1) * 100, (s.ehp / base.ehp - 1) * 100, s.life - base.life, s.es - base.es, s.mana - base.mana,
      table.concat(warn, ", ")))
    slot:SetSelItemId(orig); it:PopulateSlots()
  end
end
-- Group swaps: all flasks together (flask effects interact, so one-at-a-time can mislead), then all gear.
local function group(label, filter)
  local saved = {}
  for _, slotName in ipairs(order) do
    local d, slot = donor[slotName], it.slots[slotName]
    if d and slot and filter(slotName) then
      saved[slotName] = slot.selItemId
      local item = new("Item"):Item(d.raw); it:AddItem(item, true); slot:SetSelItemId(item.id)
    end
  end
  it:PopulateSlots()
  local s = snap()
  print(string.format("GROUP\t%s\t%+.1f\t%+.1f\t%+d\t%+d\t%.0f", label, (s.dps / base.dps - 1) * 100, (s.ehp / base.ehp - 1) * 100,
    s.life - base.life, s.es - base.es, s.dps))
  for slotName, id in pairs(saved) do it.slots[slotName]:SetSelItemId(id) end
  it:PopulateSlots()
end
group("all flasks", function(n) return n:match("^Flask") end)
group("all non-flask gear", function(n) return not n:match("^Flask") end)
group("everything", function() return true end)
