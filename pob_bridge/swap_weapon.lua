-- Equip a (two-handed) weapon in Weapon 1, optionally clearing Weapon 2, and compare key stats.
-- Usage (cwd = PathOfBuilding/src): luajit swap_weapon.lua <build.xml> <item.txt> [clear2]
local XMLPATH, ITEMPATH, CLEAR2 = assert(arg[1]), assert(arg[2]), arg[3]
local here = debug.getinfo(1, "S").source:sub(2):match("(.*/)") or "./"
dofile(here .. "pob_env.lua")
local f = assert(io.open(XMLPATH, "r")); local x = f:read("*a"); f:close()
f = assert(io.open(ITEMPATH, "r")); local itemText = f:read("*a"); f:close()
loadBuildFromXML(x, "imported")
local it, cs = build.itemsTab, build.calcsTab
local keys = { "TotalDPS", "CombinedDPS", "AverageHit", "Speed", "CritChance", "ProjectileCount", "Life", "EnergyShield", "Mana",
  "ManaUnreserved", "TotalEHP", "PhysicalMaximumHitTaken", "ChaosMaximumHitTaken", "Str", "Dex", "Int", "ReqInt", "ReqStr", "ReqDex",
  "FireResist", "ColdResist", "LightningResist", "ChaosResist", "LifeLeechGainRate", "LifeOnHit" }
local function snap()
  cs:BuildOutput(); local o, r = cs.mainOutput, {}
  for _, k in ipairs(keys) do r[k] = o[k] end
  r.ProjectileCount = cs.mainEnv.player.mainSkill.skillModList:Sum("BASE", cs.mainEnv.player.mainSkill.skillCfg, "ProjectileCount")
  return r
end
local a = snap()
local item = new("Item"):Item(itemText)
it:AddItem(item, true)
it.slots["Weapon 1"]:SetSelItemId(item.id)
if CLEAR2 then it.slots["Weapon 2"]:SetSelItemId(0) end
it:PopulateSlots()
local b = snap()
print(string.format("ROW\t%-24s %14s %14s %9s", "stat", "current", "candidate", "change"))
for _, k in ipairs(keys) do
  local p, q = a[k], b[k]
  if p ~= nil and q ~= nil then
    print(string.format("ROW\t%-24s %14.2f %14.2f %9s", k, p, q, p ~= 0 and string.format("%+.1f%%", (q - p) / math.abs(p) * 100) or ""))
  end
end
build:RefreshStatList()
for _, line in ipairs((build.controls.warnings and build.controls.warnings.lines) or {}) do print("WARN", line) end
