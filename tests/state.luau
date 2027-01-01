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
assert(State.validate(world)==world)
world.players["101"].party="2"
assert(not pcall(State.validate,world))
world.players["101"].party=false
world.stock.Tidewatch={Reed=-3}
assert(not pcall(State.validate,world))
world.stock={}
for i=1,15 do State.join(world,tostring(i)) end
assert(not pcall(State.join,world,"next"))
print("Profile identity and upgrades passed")
