local State=require("../src/server/State")
local Sailing=require("../src/server/Sailing")
local p=State.player()
assert(Sailing.sail(p,"Spindle")=="NO_ROUTE")
assert(Sailing.sail(p,"Saltglass")=="HELP_KEEPER")
p.quests.Tidewatch="done"
assert(Sailing.sail(p,"Saltglass")=="NEED Sail")
p.tools.Sail=true
assert(Sailing.sail(p,"Saltglass")=="OK")
assert(Sailing.sail(p,"Tidewatch")=="OK")
assert(p.visited.Saltglass)
print("Route and return checks passed")
