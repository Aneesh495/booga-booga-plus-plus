local State=require("../src/server/State")
local Expedition=require("../src/server/Expedition")
local w=State.world()
State.join(w,"1")
local request={site="Classic/fire",action="embark",seq=1}
local nextWorld,receipt=Expedition.apply(w,"1",request,{alive=true,present=false,campfire=false})
assert(receipt.code=="NO_FIRE")
request.seq=2
nextWorld,receipt=Expedition.apply(nextWorld,"1",request,{alive=true,present=false,campfire=true})
assert(receipt.code=="OK")
local _,dupe=Expedition.apply(nextWorld,"1",request,{})
assert(dupe.replay)
print("Campfire boundary passed")
