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
world.stock.Saltglass.Copper=11
assert(run(4,"ship","Copper/Saltglass").code=="PORT_FULL")
assert(Market.quote(world,"Tidewatch","Copper").units==3)
world.stock.Saltglass.Copper=9
assert(run(5,"ship","Copper/Saltglass").code=="OK")
world.stock.Saltglass.Copper=11
assert(Market.arrive(world,20)==0 and world.shipments["2"])
world.stock.Saltglass.Copper=10
assert(Market.arrive(world,21)==1 and world.stock.Saltglass.Copper==12)
print("Market conservation and freight passed")
