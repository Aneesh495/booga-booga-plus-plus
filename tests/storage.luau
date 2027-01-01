local Storage = require("../src/server/Storage")
local Memory = require("../src/server/Memory")
local Expedition = require("../src/server/Expedition")
local time=0
local function clock() return time end
local data,leases = Memory.new(),Memory.new()
local a=Storage.open(data,leases,"reef","first",clock)
local b=Storage.open(data,leases,"reef","second",clock)
assert(a:attach()=="OK" and b:attach()=="LEASE_BUSY")
assert(a:join("4").fresh and not a:join("4").fresh)
local req={seq=1,site="Tidewatch/shore",action="gather"}
local function act(w,id,r)
    return Expedition.apply(w,id,r,{now=time,alive=true,present=true,distance=5})
end
data.fault="before"
assert(a:act("4",req,act).code=="WRITE_UNCERTAIN")
data.fault="after"
assert(a:act("4",req,act).code=="WRITE_UNCERTAIN")
data.fault="retry"
assert(a:act("4",req,act).replay and a.world.players["4"].bag.Timber==2)
time=46
assert(b:attach()=="OK" and not b:join("4").fresh)
assert(b.world.players["4"].bag.Timber==2)
assert(a:act("4",req,act).code=="LEASE_EXPIRED")
a.leaseUntil=60
assert(a:act("4",req,act).code=="FENCED")
assert(b:act("4",req,act).replay)
print("Lease, restart and ambiguous write passed")
