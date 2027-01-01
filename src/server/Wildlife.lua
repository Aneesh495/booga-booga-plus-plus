local Chart = require(if script then game.ReplicatedStorage.Chart else "../shared/Chart")
local Inventory = require(if script then script.Parent.Inventory else "./Inventory")
local Harvest = require(if script then script.Parent.Harvest else "./Harvest")
local Wildlife = {}

function Wildlife.diet(island)
    local biome = Chart.islands[island].biome
    if biome == "volcanic" then return "Timber" end
    if biome == "desert" then return "Kelp" end
    return Harvest.forage(biome)
end

function Wildlife.feed(world,player,site,_,now,actor)
    local animal = world.animals[site.id]
    if animal and animal.owner then return "TAMED" end
    if animal and animal.feeder ~= actor and animal.expires > now then return "BUSY" end
    local food = Wildlife.diet(site.island)
    local code = Inventory.exchange(player.bag,{[food]=1},{})
    if code ~= "OK" then return code end
    if not animal or animal.expires <= now then
        animal = {feeder=actor, trust=0, biome=Chart.islands[site.island].biome}
        world.animals[site.id] = animal
    end
    animal.trust = math.min(animal.trust+1,2)
    animal.expires = now+90
    return "OK",animal.trust
end

function Wildlife.tame(world,player,site,_,now,actor)
    local animal = world.animals[site.id]
    if not animal or animal.expires <= now or animal.feeder ~= actor or animal.trust < 2 then
        return "FEED_TWICE"
    end
    if animal.owner then return "TAMED" end
    if player.companion then world.animals[player.companion] = nil end
    player.companion = site.id
    animal.owner = actor
    return "OK",Chart.islands[site.island].animal
end

return Wildlife
