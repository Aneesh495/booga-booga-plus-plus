local Chart = require(if script then game.ReplicatedStorage.Chart else "../shared/Chart")
local State = {}

function State.player()
    return {
        layout = 2, island = "Tidewatch", cave = false, visited = {Tidewatch = true},
        bag = {}, tools = {}, quests = {}, discoveries = {}, coins = 0,
        vessel = "Skiff", camp = false, companion = false, party = false,
        sequence = 0, receipts = {}, preferences = {contrast = false, calm = false, large = false},
    }
end

function State.world()
    return {
        version = Chart.version, seed = Chart.seed, revision = 0,
        players = {}, stock = {}, depleted = {}, animals = {}, parties = {}, shipments = {},
        nextParty = 1, nextCargo = 1, epoch = 0,
    }
end

function State.loadPlayer(old)
    assert(type(old) == "table", "PROFILE")
    if old.layout == 1 then
        local migrated = State.player()
        assert(Chart.islands[old.island] and type(old.items) == "table", "OLD_LAYOUT")
        migrated.bag = table.clone(old.items)
        migrated.island = old.island
        migrated.visited[old.island] = true
        migrated.coins = old.coins
        migrated.tools = table.clone(old.tools)
        migrated.quests = table.clone(old.quests)
        old = migrated
    end
    assert(old.layout == 2 and Chart.islands[old.island], "UNKNOWN_LAYOUT")
    assert(type(old.sequence)=="number" and old.sequence>=0 and old.sequence%1==0, "SEQUENCE")
    assert(type(old.receipts)=="table" and #old.receipts<=24,"RECEIPTS")
    for i,receipt in old.receipts do
        assert(receipt.seq==old.sequence-#old.receipts+i and type(receipt.code)=="string","RECEIPT_ORDER")
    end
    assert(type(old.tools)=="table" and type(old.visited)=="table" and type(old.quests)=="table", "UNLOCKS")
    assert(type(old.discoveries)=="table" and type(old.bag)=="table", "DISCOVERIES")
    for id,visited in old.visited do
        assert(visited==true and Chart.islands[id],"VISIT_ID")
    end
    for id,status in old.quests do
        assert(old.visited[id] and (status=="active" or status=="done"),"QUEST_ID")
    end
    assert(old.visited[old.island] == true, "UNVISITED")
    assert(not old.cave or Chart.caves[old.island], "INVALID_CAVE")
    assert(type(old.coins) == "number" and old.coins >= 0 and old.coins % 1 == 0, "WALLET")
    local weight = 0
    for item, count in old.bag do
        assert(type(item) == "string" and #item <= 40 and type(count) == "number"
            and count > 0 and count % 1 == 0, "STACK")
        weight += count
    end
    assert(weight <= 120, "CAPACITY")
    return old
end

function State.validate(world)
    assert(world.seed==Chart.seed and world.version==Chart.version,"WORLD_VERSION")
    assert(type(world.revision)=="number" and world.revision>=0 and world.revision%1==0,"REVISION")
    assert(type(world.epoch)=="number" and world.epoch>=0 and world.epoch%1==0,"EPOCH")
    local count=0
    for id,profile in world.players do
        assert(type(id)=="string" and #id>0 and #id<=32,"IDENTITY")
        count+=1
        assert(count<=16,"SHARD_CAPACITY")
        local p = State.loadPlayer(profile)
        if p.party then
            assert(world.parties[p.party] and world.parties[p.party].members[id],"CREW_LINK")
        end
        if p.companion then
            assert(world.animals[p.companion] and world.animals[p.companion].owner==id,"ANIMAL_LINK")
        end
        if p.camp then assert(p.camp==p.island.."/camp" or p.visited[p.camp:match("^(.*)/camp$")],"CAMP_LINK") end
        world.players[id]=p
    end
    for key,crew in world.parties do
        assert(crew.members[crew.leader] and world.players[crew.leader],"LEADER")
        local size=0
        for id in crew.members do
            size+=1
            assert(size<=4 and world.players[id] and world.players[id].party==key,"MEMBER")
        end
    end
    for _,animal in world.animals do
        if animal.owner then assert(world.players[animal.owner],"OWNER") end
    end
    for id,stock in world.stock do
        assert(Chart.islands[id],"PORT_ID")
        for _,units in stock do
            assert(type(units)=="number" and units>=0 and units<=12 and units%1==0,"STOCK")
        end
    end
    return world
end

function State.join(world, id)
    assert(type(id) == "string" and #id <= 32 and #id > 0, "IDENTITY")
    if world.players[id] then
        return State.loadPlayer(world.players[id]), false
    end
    local count=0
    for _ in world.players do count+=1 end
    assert(count<16,"SHARD_CAPACITY")
    local entry = State.player()
    world.players[id] = entry
    return entry, true
end

return State
