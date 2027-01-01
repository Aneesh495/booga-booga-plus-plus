local Storage=require("../src/server/Storage")
local Memory=require("../src/server/Memory")
local Expedition=require("../src/server/Expedition")
local data,lease=Memory.new(),Memory.new()
local now=1
local function clock() return now end
local server=Storage.open(data,lease,"local","start",clock)
assert(server:attach()=="OK")
assert(server:join("1").fresh and server:join("2").fresh)
local function issue(actor,site,action,arg,code,seq)
    local req={seq=seq or server.world.players[actor].sequence+1,site="Tidewatch/"..site,action=action,arg=arg}
    local function doAction(world,id,request)
        return Expedition.apply(world,id,request,{now=now,alive=true,present=true,distance=3,nearby={["1"]=true,["2"]=true}})
    end
    local receipt=server:act(actor,req,doAction)
    assert(receipt.code==code,receipt.code)
    return receipt
end

issue("1","shore","gather",nil,"OK")
issue("2","shore","gather",nil,"RENEWING")
issue("1","market","sell","Timber","OK")
assert(issue("1","market","sell","Timber","OK",2).replay)
issue("2","market","sell","Timber","NEED Timber")
issue("1","dock","party",nil,"OK")
issue("2","dock","join","1","OK")
issue("1","dock","give","2/Timber","OK")
assert(issue("1","dock","give","2/Timber","OK",4).replay)
assert(not server.world.players["1"].bag.Timber and server.world.players["2"].bag.Timber==1)
local first=server.world.players["1"].coins
now=70
local restored=Storage.open(data,lease,"local","next",clock)
assert(restored:attach()=="OK" and not restored:join("2").fresh)
server=restored
assert(server.world.players["1"].coins==first and server.world.players["2"].party=="1")
assert(issue("1","market","sell","Timber","OK",2).replay)
assert(server.world.players["1"].coins==first)
issue("2","market","sell","Timber","OK")
assert(server.world.stock.Tidewatch.Timber==6)
print("Two actors, duplicate transfer and restart passed")
