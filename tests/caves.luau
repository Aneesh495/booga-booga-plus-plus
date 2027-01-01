local State=require("../src/server/State")
local Chart=require("../src/shared/Chart")
local Expedition=require("../src/server/Expedition")
local Caves=require("../src/server/Caves")
local count=0
for id,cave in Chart.caves do
    local world=State.world()
    local p=State.join(world,"1")
    p.island=id
    p.visited[id]=true
    local function go(site,action,arg,code)
        local req={seq=world.players["1"].sequence+1,site=id.."/"..site,action=action,arg=arg}
        local receipt
        world,receipt=Expedition.apply(world,"1",req,{distance=2,alive=true,present=true,now=10})
        assert(receipt.code==code,receipt.code)
    end
    go("mouth","enter",nil,"OK")
    local warning=Caves.hazard(world.players["1"],0)
    assert(warning.active and warning.name==cave.hazard)
    assert(Caves.exposure(world.players["1"],1,0)==warning.damage)
    assert(Caves.exposure(world.players["1"],warning.radius+1,0)==0)
    if cave.hazard~="Thorns" then
        assert(Caves.exposure(world.players["1"],1,warning.untilChange)==0)
    end
    go("exit","rope","hazard","OK")
    go("hazard","rope","deep","CLEAR_HAZARD")
    go("deep","mine",nil,"CLEAR_HAZARD")
    go("hazard","clear",cave.method,"NEED "..cave.gear)
    world.players["1"].tools[cave.gear]=true
    go("hazard","clear",cave.method,"OK")
    go("hazard","rope","deep","OK")
    go("deep","mine",nil,"OK")
    go("deep","rope","hazard","OK")
    go("hazard","rope","exit","OK")
    go("deep","mine",nil,"RENEWING")
    go("exit","leave",nil,"OK")
    assert(world.players["1"].bag[cave.vein]==1)
    count+=1
end
assert(count==6)
print("Six cave paths passed")
