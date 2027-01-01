local Chart=require("../src/shared/Chart")
local Keeper=require("../src/server/Keeper")
local Harvest=require("../src/server/Harvest")
local ids={}
for i,id in Chart.order do
    assert(not ids[id] and Keeper.task(id))
    ids[id]=true
    assert(Harvest.forage(Chart.islands[id].biome))
    if i>1 then assert(Chart.routes[Chart.order[i-1].."/"..id]) end
end
print("Validated "..#Chart.order.." keeper routes")
