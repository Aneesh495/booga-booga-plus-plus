local Chart = require(if script then game.ReplicatedStorage.Chart else "../shared/Chart")
local Inventory = require(if script then script.Parent.Inventory else "./Inventory")
local Harvest = require(if script then script.Parent.Harvest else "./Harvest")
local Sailing = require(if script then script.Parent.Sailing else "./Sailing")
local Market = {}
local prices = {Timber=3, Reed=3, Resin=4, Kelp=4, Fur=5, Flax=4, Bark=3, Ash=3, Spice=5,
    Copper=5, Tin=5, Iron=7, Silver=9, Gold=12, Salt=4, Wire=6, Bronze=8, Steel=10, Stew=5}

function Market.initial(id, item)
    local island = Chart.islands[id]
    if item == island.ore or item == Harvest.forage(island.biome) then return 6 end
    if item == "Timber" then return 4 end
    return 0
end

function Market.quote(world,id,item)
    local base = prices[item]
    if not base then return nil end
    local entry = world.stock[id]
    local units = entry and entry[item] or Market.initial(id,item)
    local price = math.max(2,base + math.floor((5-units)/2))
    return {buy=price, sell=math.max(1,price-2), units=units}
end

local function set(world,id,item,units)
    world.stock[id] = world.stock[id] or {}
    world.stock[id][item] = units
end

function Market.buy(world,player,site,item)
    local quote = Market.quote(world,site.island,item)
    if not quote then return "UNLISTED" end
    if quote.units == 0 then return "SOLD_OUT" end
    if player.coins < quote.buy then return "NEED_COINS" end
    local code = Inventory.exchange(player.bag, {}, {[item]=1})
    if code ~= "OK" then return code end
    player.coins -= quote.buy
    set(world,site.island,item,quote.units-1)
    return "OK",quote.buy
end

function Market.sell(world,player,site,item)
    local quote = Market.quote(world,site.island,item)
    if not quote then return "UNLISTED" end
    if quote.units >= 12 then return "STOCK_FULL" end
    local code = Inventory.exchange(player.bag, {[item]=1}, {})
    if code ~= "OK" then return code end
    player.coins += quote.sell
    set(world,site.island,item,quote.units+1)
    return "OK",quote.sell
end

-- A courier reserves existing stock, pays a fee and delivers along one charted edge.
function Market.ship(world,player,site,arg,now,actor)
    if not arg then return "CARGO" end
    local item,dest = arg:match("^([^/]+)/([^/]+)$")
    if not item or not player.visited[dest] or not Sailing.edge(site.island,dest) then
        return "NO_ROUTE"
    end
    local quote = Market.quote(world,site.island,item)
    if not quote or quote.units < 2 then return "NOT_ENOUGH_STOCK" end
    if player.coins < 1 then return "NEED_COINS" end
    local backlog = 0
    local reserved = 0
    for _, job in world.shipments do
        backlog += 1
        if job.to == dest and job.item == item then reserved += 2 end
    end
    if backlog >= 48 then return "FREIGHT_LIMIT" end
    if Market.quote(world,dest,item).units + reserved > 10 then return "PORT_FULL" end
    local route = Sailing.edge(site.island,dest)
    local key = tostring(world.nextCargo)
    world.nextCargo += 1
    world.shipments[key] = {from=site.island,to=dest,item=item,owner=actor,arrive=now+route.seconds}
    set(world,site.island,item,quote.units-2)
    player.coins -= 1
    return "OK",key
end

function Market.arrive(world,now)
    local delivered = 0
    local ordered = {}
    for key,job in world.shipments do
        if job.arrive <= now then table.insert(ordered,key) end
    end
    table.sort(ordered,function(a,b)
        local left, right = world.shipments[a], world.shipments[b]
        if left.arrive==right.arrive then return tonumber(a)<tonumber(b) end
        return left.arrive<right.arrive
    end)
    for _,key in ordered do
        local job=world.shipments[key]
        if job then
            local quote = Market.quote(world,job.to,job.item)
            if quote.units <= 10 then
                set(world,job.to,job.item,quote.units+2)
                world.shipments[key] = nil
                delivered += 1
            end
        end
    end
    return delivered
end

function Market.list(world,id)
    local entries = {}
    for item in prices do
        local quote = Market.quote(world,id,item)
        if quote.units > 0 or world.stock[id] and world.stock[id][item] then
            entries[item] = quote
        end
    end
    return entries
end

return Market
