local Chart = require(if script then game.ReplicatedStorage.Chart else "../shared/Chart")
local Inventory = require(if script then script.Parent.Inventory else "./Inventory")
local Survival = {}
local climates = {
    marsh={"Cloud","Drizzle","Clear","Storm"}, reef={"Clear","Squall","Cloud","Clear"},
    tundra={"Snow","Clear","Blizzard","Snow"}, highland={"Wind","Clear","Storm","Cloud"},
    volcanic={"Ashfall","Clear","Cloud","Ashfall"}, desert={"Heat","Clear","Wind","Heat"},
    mangrove={"Drizzle","Storm","Clear","Cloud"}, forest={"Cloud","Drizzle","Clear","Wind"}
}

function Survival.weather(id,now)
    local island = Chart.islands[id]
    local cycle = climates[island.biome]
    return cycle[(math.floor(now/90) + Chart.seed + island.x + island.z) % #cycle + 1]
end

function Survival.stormBlocks(player,site,now)
    if site.cave or site.key ~= "vein" then return false end
    local weather = Survival.weather(site.island,now)
    return (weather == "Storm" or weather == "Squall") and not player.tools.Oilskin
end

function Survival.camp(_,player,site)
    if player.camp == site.id then return "ALREADY_CAMPED" end
    if not player.tools.Shelter then return "NEED Shelter" end
    local code = Inventory.exchange(player.bag,{Timber=1},{})
    if code ~= "OK" then return code end
    player.camp = site.id
    return "OK",site.island
end

function Survival.rest(_,player,site,_,now)
    if player.camp ~= site.id then return "NO_CAMP" end
    if (player.lastRest or 0) > now then return "RESTING" end
    local food = if player.bag.Stew then "Stew" else "Timber"
    local code = Inventory.exchange(player.bag,{[food]=1},{})
    if code ~= "OK" then return code end
    player.lastRest = now+60
    return "OK",if food == "Stew" then 35 else 12
end

function Survival.exposure(player,now)
    if player.cave or player.camp == player.island .. "/camp" then return 0 end
    local weather = Survival.weather(player.island,now)
    if weather == "Blizzard" and not player.tools.Coat then return 2 end
    if weather == "Ashfall" and not player.tools.Veil then return 1 end
    if weather == "Heat" and not player.tools.Veil then return 1 end
    return 0
end

return Survival
