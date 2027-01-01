local State = require("../src/server/State")
local world = State.world()
local a, fresh = State.join(world, "101")
assert(fresh and a.visited.Tidewatch)
a.coins = 2
local b, again = State.join(world, "101")
assert(not again and a == b and b.coins == 2)
local v1 = {layout=1,island="Tidewatch",coins=3,items={Reed=2},tools={},quests={}}
local migrated = State.loadPlayer(v1)
assert(migrated.layout==2 and migrated.bag.Reed==2 and v1.layout==1)
migrated.bag.Reed = 121
assert(not pcall(State.loadPlayer,migrated))
assert(not pcall(State.loadPlayer,{layout=9}))
print("Profile identity and upgrades passed")
