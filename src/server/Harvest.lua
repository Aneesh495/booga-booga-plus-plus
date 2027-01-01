local Chart = require(if script then game.ReplicatedStorage.Chart else "../shared/Chart")
local Inventory = require(if script then script.Parent.Inventory else "./Inventory")
local Harvest = {}
local Survival = require(if script then script.Parent.Survival else "./Survival")
local yields = {
    marsh = "Reed", forest = "Resin", reef = "Kelp", tundra = "Fur",
    volcanic = "Ash", desert = "Spice", highland = "Flax", mangrove = "Bark",
}
local delay = {shore=8, grove=13, vein=24, deep=55}

function Harvest.forage(biome)
    return assert(yields[biome], "BIOME")
end

function Harvest.take(world, player, site, now)
    local island = Chart.islands[site.island]
    if Survival.stormBlocks(player,site,now) then return "STORM" end
    local available = world.depleted[site.id] or 0
    if available > now then return "RENEWING", available-now end
    local item, count
    if site.key == "shore" then
        item, count = "Timber", 2
    elseif site.key == "grove" then
        item, count = Harvest.forage(island.biome), 3
    elseif site.key == "vein" then
        item, count = island.ore, 2
        if island.ore ~= "Copper" and not player.tools.Pick then return "NEED Pick" end
    elseif site.key == "deep" then
        local cave = Chart.caves[site.island]
        if not player.discoveries[site.id .. "/pass"] then return "CLEAR_HAZARD" end
        item, count = cave.vein, 1
    else
        return "WRONG_SITE"
    end
    if player.companion and site.key == "grove" then
        local animal = world.animals[player.companion]
        if animal and animal.biome == island.biome then count += 1 end
    end
    local code = Inventory.exchange(player.bag, {}, {[item]=count})
    if code == "OK" then
        world.depleted[site.id] = now + delay[site.key]
        player.discoveries[site.id] = true
    end
    return code, item
end

return Harvest
