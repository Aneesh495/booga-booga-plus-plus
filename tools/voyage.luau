local State = require("../src/server/State")
local Expedition = require("../src/server/Expedition")
local Chart = require("../src/shared/Chart")
local Storage = require("../src/server/Storage")
local Memory = require("../src/server/Memory")
local serde = require("@lune/serde")
local fs = require("@lune/fs")
local process = require("@lune/process")

local time = 1
local function clock() return time end
local store, leases = Memory.new(), Memory.new()
local db = Storage.open(store,leases,"coast","first",clock)
assert(db:attach()=="OK")
local id = "1"
assert(db:join(id).fresh)
local records = {}
local function execute(world,actor,request)
    return Expedition.apply(world,actor,request,{
        now=time,alive=true,present=request.action~="embark",campfire=true,distance=3,
    })
end
local function action(key,command,arg)
    local p = db.world.players[id]
    local site = if command=="embark" then "Classic/fire" else p.island.."/"..key
    local request = {seq=p.sequence+1,site=site,action=command,arg=arg}
    local receipt = db:act(id,request,execute)
    assert(receipt.code=="OK",site.." "..command.." "..(arg or "").." "..receipt.code)
    local replay = db:act(id,request,execute)
    assert(replay.replay and replay.seq==receipt.seq and replay.revision==receipt.revision)
    local current = db.world.players[id]
    local record = {request=request,revision=receipt.revision,code=receipt.code,time=time,
        location=current.island,depth=current.cave,coins=current.coins,bag=current.bag,tools=current.tools}
    table.insert(records,record)
    if not process.args[1] then print(request.seq,site,command,arg or "",receipt.code) end
end

local function gather(key,quantity)
    for _=1,quantity or 1 do
        time+=60
        assert(db:renew())
        if key=="vein" then
            local p = db.world.players[id]
            local weather = require("../src/server/Survival").weather(p.island,time)
            while weather=="Storm" or weather=="Squall" do
                time+=90
                assert(db:renew())
                weather=require("../src/server/Survival").weather(p.island,time)
            end
        end
        action(key,if key=="vein" then "mine" else "gather")
    end
end

local function craft(name)
    local entry=require("../src/shared/Recipes")[name]
    action("bench",if entry.tool then "craft" else "process",name)
end

local function cave()
    local def=Chart.caves[db.world.players[id].island]
    action("mouth","enter")
    action("exit","rope","hazard")
    action("hazard","clear",def.method)
    action("hazard","rope","deep")
    action("deep","mine")
    action("deep","rope","hazard")
    action("hazard","rope","exit")
    action("exit","leave")
end

local function finish(destination)
    action("keeper","talk")
    action("keeper","deliver")
    action("dock","sail",destination)
end

action("fire","embark")
gather("shore",4)
gather("grove",4)
gather("vein",4)
craft("Sail")
craft("Pick")
craft("Wire")
craft("Wire")
craft("Wire")
craft("Shelter")
action("camp","camp")
action("camp","rest")
action("wild","feed")
action("wild","feed")
action("wild","tame")
finish("Saltglass")
gather("grove",2)
gather("vein",2)
craft("Reed float")
craft("Bronze")
cave()
finish("Spindle")
gather("grove",2)
gather("shore",4)
craft("Shears")
cave()
finish("Coldstep")
gather("grove",2)
craft("Coat")
craft("Cutter")
finish("Shalehook")
gather("grove")
gather("vein",2)
craft("Brace")
finish("Rimewell")
gather("vein")
cave()
finish("Gloomfen")
gather("grove")
craft("Salve")
finish("Kiln")
gather("grove")
craft("Steel")
craft("Steel")
cave()
finish("Suncairn")
gather("grove")
craft("Veil")
cave()
craft("Lens")
craft("Dhow")
finish("Needle")
craft("Thread")
finish("Undertow")
craft("Anchor")
cave()
finish("Far Lantern")
gather("vein")
craft("Ingot")
finish("Tidewatch")
action("dock","return")

local final = db.world.players[id]
assert(final.bag.Beacon==1 and final.island=="Tidewatch")
for _, island in Chart.order do
    assert(final.visited[island] and final.quests[island]=="done")
end
time+=46
local nextSession = Storage.open(store,leases,"coast","second",clock)
assert(nextSession:attach()=="OK" and not nextSession:join(id).fresh)
assert(nextSession.world.players[id].bag.Beacon==1 and nextSession.world.players[id].sequence==#records)
if process.args[1] then
    fs.writeFile(process.args[1],serde.encode("json",{schema=1,seed=Chart.seed,mode="lune",steps=records},true))
end
print("Voyage",#records,"actions, 12 keepers, 6 caves, 1 beacon, restart passed")
