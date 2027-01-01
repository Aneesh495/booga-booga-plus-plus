local Loadout=require("../src/server/Loadout")
local data={level=1,inventory={{name="Log",quantity=2}},toolbar={{name="Rock"},{}}}
local items={Campfire={recipe={Log=2}}, Raft={recipe={Log=2}}}
local initial=Loadout.read(data,items)
assert(initial.canCamp and initial.canRaft and initial.toolbar[1]=="Rock")
data.inventory[1].quantity=1
assert(not Loadout.read(data,items).canCamp and initial.logs==2)
print("Classic loadout passed")
