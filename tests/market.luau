local State=require("../src/server/State")
local Expedition=require("../src/server/Expedition")
local Market=require("../src/server/Market")
local world=State.world()
local p=State.join(world,"1")
p.visited.Saltglass=true
p.coins=30
local function run(seq,action,arg)
    local req={seq=seq,site="Tidewatch/market",action=action,arg=arg}
    local result
    world,result=Expedition.apply(world,"1",req,{now=10,alive=true,present=true,distance=2})
    return result
end
assert(run(1,"buy","Copper").code=="OK")
assert(run(1,"buy","Copper").replay)
assert(world.players["1"].bag.Copper==1 and Market.quote(world,"Tidewatch","Copper").units==5)
assert(run(2,"sell","Gold").code=="NEED Gold")
assert(run(3,"ship","Copper/Saltglass").code=="OK")
assert(run(3,"ship","Copper/Saltglass").replay)
assert(Market.arrive(world,14)==0)
assert(Market.arrive(world,15)==1 and Market.arrive(world,20)==0)
assert(Market.quote(world,"Saltglass","Copper").units==2)
assert(Market.quote(world,"Tidewatch","Copper").units==3)
print("Market conservation and freight passed")
