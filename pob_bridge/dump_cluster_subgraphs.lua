-- Print which allocated cluster-jewel nodes belong to which jewel socket, as JSON {socketNodeId: [nodeIds]}.
-- Usage (cwd = PathOfBuilding/src): luajit dump_cluster_subgraphs.lua <build.xml>
local XMLPATH = assert(arg[1])
local here = debug.getinfo(1, "S").source:sub(2):match("(.*/)") or "./"
dofile(here .. "pob_env.lua")
local dkjson = require("dkjson")
local f = assert(io.open(XMLPATH, "r")); local x = f:read("*a"); f:close()
loadBuildFromXML(x, "imported")
local spec = build.spec
local out = {}
for _, sg in pairs(spec.subGraphs) do
  local sock = tostring(sg.parentSocket.id)
  out[sock] = out[sock] or {}
  for _, n in ipairs(sg.nodes) do
    if spec.allocNodes[n.id] then table.insert(out[sock], n.id) end
  end
end
io.stdout:write("JSON", dkjson.encode(out), "\n")
