local Chart = require(if script then game.ReplicatedStorage.Chart else "../shared/Chart")
local Recipes = require(if script then game.ReplicatedStorage.Recipes else "../shared/Recipes")
local Keeper = require(if script then script.Parent.Keeper else "./Keeper")
local Harvest = require(if script then script.Parent.Harvest else "./Harvest")
local Sites = require(if script then game.ReplicatedStorage.Sites else "../shared/Sites")
local Catalog = {}

function Catalog.validate()
    local keys, biomes, materials = {},{}, {Timber=true}
    local worldSites=Sites.build()
    local count,caves=0,0
    for i,id in Chart.order do
        local island=Chart.islands[id]
        assert(island and not keys[id],"ISLAND_ID")
        keys[id]=true
        biomes[island.biome]=true
        materials[island.ore]=true
        materials[Harvest.forage(island.biome)]=true
        local job=Keeper.task(id)
        assert(job and job.reward>0 and (job.tool or job.cost),"QUEST")
        for name in job.gift or {} do materials[name]=true end
        if job.tool then assert(Recipes[job.tool] and Recipes[job.tool].tool,"QUEST_TOOL") end
        local nextId=Chart.order[i%#Chart.order+1]
        local edge=Chart.routes[id.."/"..nextId]
        assert(edge and edge.from==id and edge.to==nextId,"ROUTE")
        assert(edge.vessel=="Skiff" or Recipes[edge.vessel].vessel,"VESSEL")
        assert(worldSites[id.."/dock"] and worldSites[id.."/keeper"],"ANCHORS")
        local cave=Chart.caves[id]
        if cave then
            caves+=1
            assert(Recipes[cave.gear] and Recipes[cave.gear].tool,"CAVE_GEAR")
            assert(worldSites[id.."/deep"] and worldSites[id.."/hazard"],"CAVE_STATIONS")
            materials[cave.vein]=true
        end
    end
    for id in Chart.islands do assert(keys[id],"UNLISTED_ISLAND") end
    for _ in biomes do count+=1 end
    assert(#Chart.order==12 and caves==6 and count>=6,"COVERAGE")
    for _,recipe in Recipes do
        for name,amount in recipe.output or {} do
            assert(amount>0 and amount%1==0,"RECIPE_OUTPUT")
            materials[name]=true
        end
        if recipe.requires then assert(Recipes[recipe.requires].tool,"RECIPE_TOOL") end
    end
    for _,recipe in Recipes do
        for name,amount in recipe.cost do
            assert(materials[name] and amount>0 and amount%1==0,"RECIPE_INPUT")
        end
    end
    for id in keys do
        for name in Keeper.task(id).cost or {} do assert(materials[name],"QUEST_INPUT") end
    end
    for _,route in Chart.routes do
        assert(materials[route.cargo] or Recipes[route.cargo] and Recipes[route.cargo].tool,"ROUTE_CARGO")
    end
    return materials
end

return Catalog
