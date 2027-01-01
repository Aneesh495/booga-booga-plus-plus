local Navigation=require("../src/shared/Navigation")
local Chart=require("../src/shared/Chart")
local State=require("../src/server/State")
local p=State.player()
assert(not Navigation.path(p.visited,"Tidewatch","Saltglass"))
p.quests.Tidewatch="done"
assert(Navigation.nextObjective(p)=="Cross Reed channel to Saltglass")
p.visited.Saltglass=true
p.visited.Spindle=true
p.quests.Saltglass="done"
assert(Navigation.nextObjective(p)=="Sail to Saltglass to reach Spindle")
assert(#Navigation.path(p.visited,"Tidewatch","Spindle")==3)
for _,id in Chart.order do p.visited[id]=true end
assert(#Navigation.path(p.visited,"Tidewatch","Far Lantern")==2)
p.cave=true
assert(Navigation.nextObjective(p)=="Reach the exit rope")
print("Charted route and onboarding hints passed")
