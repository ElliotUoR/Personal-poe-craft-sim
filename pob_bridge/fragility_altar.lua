-- Fragility vs the Eater altar downside "(10-20)% reduced Recovery Rate of Life, Mana and Energy
-- Shield per Endurance Charge" for a build that holds maximum charges (e.g. from a charge shrine).
-- Usage (cwd = PathOfBuilding/src): luajit fragility_altar.lua <build.xml>
local XMLPATH = assert(arg[1])
local here = debug.getinfo(1, "S").source:sub(2):match("(.*/)") or "./"
dofile(here .. "pob_env.lua")
local f = assert(io.open(XMLPATH, "r")); local x = f:read("*a"); f:close()
loadBuildFromXML(x, "imported")
local cs, ct, spec, it = build.calcsTab, build.configTab, build.spec, build.itemsTab
local cl = ct.configSets[ct.activeConfigSetId].customModsList
local DOWNSIDE = "20% reduced Recovery Rate of Life, Mana and Energy Shield per Endurance Charge"
local mods, extra = modLib.parseMod(DOWNSIDE)
print("PARSE", mods and #mods or 0, extra and ("unparsed: " .. extra) or "ok")
local fragNode, fragItem
for nodeId, itemId in pairs(spec.jewels) do
  local j = it.items[itemId]
  if j and j.name and j.name:find("Fragility") then fragNode, fragItem = nodeId, itemId end
end
local function setFragility(on)
  spec.jewels[fragNode] = on and fragItem or 0
  if it.sockets[fragNode] then it.sockets[fragNode]:SetSelItemId(on and fragItem or 0) end
  build.buildFlag = true
end
local function setDownside(on)
  for i = #cl, 1, -1 do if cl[i].title == "altar downside" then table.remove(cl, i) end end
  if on then cl[#cl + 1] = { title = "altar downside", enabled = true, text = DOWNSIDE } end
end
local function run(label, frag, down, charges)
  setFragility(frag); setDownside(down)
  ct.input.useEnduranceCharges, ct.input.useFrenzyCharges, ct.input.usePowerCharges = charges, charges, charges
  ct:BuildModList(); cs:BuildOutput()
  local o = cs.mainOutput
  print(string.format("ROW\t%-46s End %s/%s  TotalDPS %9.0f  EHP %6.0f  PhysDR %s%%  LifeLeech/s %6.1f  LifeRegen/s %6.1f  ManaRegen/s %6.1f",
    label, tostring(o.EnduranceCharges), tostring(o.EnduranceChargesMax), o.TotalDPS or 0, o.TotalEHP or 0,
    tostring(o.PhysicalDamageReduction), o.LifeLeechGainRate or 0, o.LifeRegenRecovery or 0, o.ManaRegenRecovery or o.ManaRegen or 0))
end
run("no charges, no altar (as exported)", true, false, false)
run("max charges, Fragility, no altar", true, false, true)
run("max charges, NO Fragility, no altar", false, false, true)
run("max charges, Fragility, altar downside", true, true, true)
run("max charges, NO Fragility, altar downside", false, true, true)
