local State=require("../src/server/State")
local Expedition=require("../src/server/Expedition")
local w=State.world()
State.join(w,"a").bag.Timber=3
State.join(w,"b").bag.Reed=120
local function act(id,action,arg,code,near)
    local req={site="Tidewatch/dock",action=action,arg=arg,seq=w.players[id].sequence+1}
    local receipt
    w,receipt=Expedition.apply(w,id,req,{distance=2,now=0,present=true,alive=true,nearby=near})
    assert(receipt.code==code,receipt.code)
end
act("a","party",nil,"OK")
act("b","join","1","NO_LEADER")
act("b","join","1","OK",{a=true})
act("a","give","b/Timber","NO_RECIPIENT")
act("a","give","b/Timber","BAG_FULL",{b=true})
assert(w.players.a.bag.Timber==3)
w.players.b.bag.Reed=1
act("a","give","b/Timber","OK",{b=true})
assert(w.players.b.bag.Timber==1 and w.players.a.bag.Timber==2)
act("a","leaveParty",nil,"OK")
assert(not w.players.b.party and not w.parties["1"])
print("Crew transfer and rollback passed")
