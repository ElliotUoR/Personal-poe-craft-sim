-- DPS of a build under fixed, shared scenarios (so two builds' own configs don't skew a comparison).
-- Usage (cwd = PathOfBuilding/src): luajit compare_builds_normalised.lua <build.xml> <label>
local XMLPATH, LABEL = assert(arg[1]), arg[2] or "build"
local here = debug.getinfo(1, "S").source:sub(2):match("(.*/)") or "./"
dofile(here .. "pob_env.lua")
local f = assert(io.open(XMLPATH, "r")); local x = f:read("*a"); f:close()
loadBuildFromXML(x, "imported")
local ct, cs = build.configTab, build.calcsTab
local keys = { "enemyIsBoss", "buffUnholyMight", "multiplierWitheredStackCount", "useEnduranceCharges", "useFrenzyCharges",
  "usePowerCharges", "conditionLowLife", "buffOnslaught", "conditionCritRecently", "conditionKilledRecently", "useInspirationCharges",
  "conditionUsingFlask", "enemyChaosResist" }
local saved = {}
for _, k in ipairs(keys) do saved[k] = ct.input[k] end
local cfg = {}
for _, k in ipairs(keys) do cfg[#cfg + 1] = k .. "=" .. tostring(saved[k]) end
print("CONFIG\t" .. LABEL .. "\t" .. table.concat(cfg, " "))
local function run(name, set)
  for _, k in ipairs(keys) do ct.input[k] = saved[k] end
  for k, v in pairs(set) do ct.input[k] = v end
  ct:BuildModList(); cs:BuildOutput()
  local o = cs.mainOutput
  print(string.format("SCEN\t%s\t%s\t%.0f\t%.0f", LABEL, name, o.TotalDPS or 0, o.TotalEHP or 0))
end
run("own config", {})
local base = { enemyIsBoss = "Pinnacle" }
local function with(t) local r = {} for k, v in pairs(base) do r[k] = v end for k, v in pairs(t) do r[k] = v end return r end
run("pinnacle, no UM, no wither, no charges", with({ buffUnholyMight = false, multiplierWitheredStackCount = 0, useEnduranceCharges = false, useFrenzyCharges = false, usePowerCharges = false }))
run("pinnacle, UM on, no wither, no charges", with({ buffUnholyMight = true, multiplierWitheredStackCount = 0, useEnduranceCharges = false, useFrenzyCharges = false, usePowerCharges = false }))
run("pinnacle, UM on, 15 wither, no charges", with({ buffUnholyMight = true, multiplierWitheredStackCount = 15, useEnduranceCharges = false, useFrenzyCharges = false, usePowerCharges = false }))
run("pinnacle, UM on, 15 wither, max charges", with({ buffUnholyMight = true, multiplierWitheredStackCount = 15, useEnduranceCharges = true, useFrenzyCharges = true, usePowerCharges = true }))
