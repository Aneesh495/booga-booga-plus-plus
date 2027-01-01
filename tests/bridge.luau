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
local back={site="Classic/return",action="return",seq=3}
local new,r=Expedition.apply(nextWorld,"1",back,{present=true,alive=true})
assert(r.code=="OK")
new.players["1"].cave=true
back.seq=4
assert(select(2,Expedition.apply(new,"1",back,{present=true,alive=true})).code=="RETURN_UNAVAILABLE")
print("Campfire boundary passed")
