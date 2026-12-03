-- Damage-type conversion report for the main skill: every convert/gain-as source with its origin,
-- final hit damage per type, enemy resistances and the main skill's gems.
-- Usage (cwd = PathOfBuilding/src): luajit conversion_report.lua <build.xml>
local XMLPATH = assert(arg[1])
local here = debug.getinfo(1, "S").source:sub(2):match("(.*/)") or "./"
dofile(here .. "pob_env.lua")
local f = assert(io.open(XMLPATH, "r")); local x = f:read("*a"); f:close()
loadBuildFromXML(x, "imported")
local cs = build.calcsTab
local env = cs.mainEnv
local skill = env.player.mainSkill
local ml, cfg = skill.skillModList, skill.skillCfg
local o = cs.mainOutput
local types = { "Physical", "Lightning", "Cold", "Fire", "Chaos" }
local function srcs(name, kind)
  local out = {}
  for _, m in ipairs(ml:Tabulate(kind or "BASE", cfg, name) or {}) do
    if m.value ~= 0 then out[#out + 1] = string.format("%g from %s", m.value, tostring(m.mod.source)) end
  end
  return out
end
print("SKILL", skill.activeEffect.grantedEffect.name)
local g = build.skillsTab.socketGroupList[build.mainSocketGroup]
local gems = {}
for _, gem in ipairs(g.gemList) do gems[#gems + 1] = gem.nameSpec .. " " .. gem.level .. "/" .. gem.quality end
print("GEMS", table.concat(gems, ", "))
local generic = { "ElementalDamageConvertTo", "NonChaosDamageConvertTo", "ElementalDamageGainAs", "NonChaosDamageGainAs",
  "DamageGainAs", "DamageConvertTo" }
for _, from in ipairs(types) do
  for _, to in ipairs(types) do
    if from ~= to then
      for _, kind in ipairs({ "ConvertTo", "GainAs" }) do
        for _, pre in ipairs({ "", "Skill" }) do
          local nm = pre .. from .. "Damage" .. kind .. to
          for _, s in ipairs(srcs(nm)) do print("CONV", nm, s) end
        end
      end
    end
  end
end
for _, pre in ipairs(generic) do
  for _, to in ipairs(types) do
    for _, s in ipairs(srcs(pre .. to)) do print("CONV", pre .. to, s) end
  end
end
-- final damage per type on the hit (spell output is on mainOutput)
for _, t in ipairs(types) do
  print("HIT", t, string.format("%.0f - %.0f", o[t .. "Min"] or 0, o[t .. "Max"] or 0))
end
local e = env.enemyDB
for _, t in ipairs(types) do
  print("ENEMYRES", t, e:Sum("BASE", nil, t .. "Resist"), "player pen/exposure:",
    ml:Sum("BASE", cfg, t .. "Penetration"), ml:Sum("BASE", cfg, "ElementalPenetration"))
end
print("CONFIG enemyIsBoss", tostring(build.configTab.input.enemyIsBoss))
-- chaos-specific multipliers
for _, nm in ipairs({ "ChaosDamage", "Damage", "ElementalDamage", "PhysicalDamage" }) do
  local inc = ml:Sum("INC", cfg, nm); local more = ml:More(cfg, nm)
  print("SCALE", nm, string.format("inc %d%%  more x%.2f", inc, more))
end
for _, nm in ipairs({ "ChaosDamageTaken", "DamageTaken" }) do
  print("ENEMYTAKEN", nm, e:Sum("INC", nil, nm), string.format("x%.2f", e:More(nil, nm)))
end
print("WITHER", tostring(e:Sum("BASE", nil, "Multiplier:WitheredStack")), tostring(build.configTab.input.multiplierWitheredStackCount))
