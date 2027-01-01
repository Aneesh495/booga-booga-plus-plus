local State = require("../src/server/State")
local Tx = require("../src/server/Transactions")
local world = State.world()
State.join(world,"19")
local req = {seq=1,site="Tidewatch/shore",action="collect"}
local function gain(w,id)
    w.players[id].coins += 1
    return "OK"
end
world = Tx.run(world,"19",req,gain)
local copy, receipt = Tx.run(world,"19",req,gain)
assert(copy==world and receipt.replay and world.players["19"].coins==1)
req.action="trade"
assert(select(2,Tx.run(world,"19",req,gain)).code=="CONFLICT")
req.seq=2
local bad, failed = Tx.run(world,"19",req,function(w,id)
    w.players[id].coins=42
    return "EMPTY"
end)
assert(failed.code=="EMPTY" and bad.players["19"].coins==1 and bad.players["19"].sequence==2)
req.seq=3
assert(select(2,Tx.run(bad,"19",req,error)).code=="RETRY")
assert(bad.players["19"].sequence==2)
req.seq=4
assert(select(2,Tx.run(bad,"19",req,gain)).code=="GAP")
req.seq=0/0
assert(select(2,Tx.run(bad,"19",req,gain)).code=="BAD_REQUEST")
for i=3,32 do
    req.seq=i
    bad=Tx.run(bad,"19",req,gain)
end
req.seq=1
assert(select(2,Tx.run(bad,"19",req,gain)).code=="EXPIRED")
print("Replay, conflict, rejection and recovery passed")
