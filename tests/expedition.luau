local State = require("../src/server/State")
local Expedition = require("../src/server/Expedition")
local world = State.world()
local actor = "101"
State.join(world, actor)
local function perform(key, action, arg, expected, distance)
    local req = {site="Tidewatch/"..key, action=action, seq=world.players[actor].sequence+1, arg=arg}
    local nextWorld, receipt = Expedition.apply(world,actor,req,{alive=true,present=true,distance=distance or 3,now=40})
    assert(receipt.code==expected,receipt.code)
    world=nextWorld
    return req
end
perform("keeper","talk","spare","INVALID_ARGUMENT")
perform("keeper","talk",nil,"OK")
perform("bench","craft",nil,"INVALID_ARGUMENT")
perform("dock","sail","Unknown","UNKNOWN_ISLAND")
perform("shore","gather",nil,"TOO_FAR",15)
perform("shore","gather",nil,"OK")
perform("grove","gather",nil,"OK")
perform("grove","craft","Sail","WRONG_ACTION")
local req=perform("bench","craft","Sail","OK")
local _, receipt=Expedition.apply(world,actor,req,{})
assert(receipt.replay and world.players[actor].bag.Reed==1)
perform("keeper","deliver",nil,"OK")
assert(world.players[actor].coins==4)
print("Tidewatch expedition passed")
