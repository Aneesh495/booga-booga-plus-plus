local function module(name)
    if script then return require(script.Parent[name]) end
    return require("./" .. name)
end
local Chart = require(if script then game.ReplicatedStorage.Chart else "../shared/Chart")
local Recipes = require(if script then game.ReplicatedStorage.Recipes else "../shared/Recipes")
local Navigation = require(if script then game.ReplicatedStorage.Navigation else "../shared/Navigation")
local Keeper = module("Keeper")
local Caves = module("Caves")
local Wildlife = module("Wildlife")
local Market = module("Market")
local Sailing = module("Sailing")
local Survival = module("Survival")
local Harvest = module("Harvest")
local View = {}

local function sorted(dict)
    local list = {}
    for name in dict do table.insert(list,name) end
    table.sort(list)
    return list
end

local function cost(items)
    local parts = {}
    for _, name in sorted(items) do
        table.insert(parts,items[name].." "..name)
    end
    return table.concat(parts,", ")
end

local function dock(world, player, id, nearby, add)
    for _, destination in Chart.order do
        local route, reverse = Sailing.edge(player.island,destination)
        if route and (not reverse or player.visited[destination]) then
            local need = if player.visited[destination] then "charted" else route.vessel.." + "..route.cargo
            add("sail",destination,destination.."  •  "..route.passage.."  •  "..need)
        end
    end
    add("return",nil,"Return to Classic")
    if player.party then
        add("leaveParty",nil,"Leave crew "..player.party)
        for _, other in sorted(nearby) do
            if other ~= id and world.players[other].party == player.party then
                for _, item in sorted(player.bag) do
                    add("give",other.."/"..item,"Give "..item.." to "..nearby[other])
                end
            end
        end
    else
        add("party",nil,"Create crew")
        for _, crewId in sorted(world.parties) do
            local leader = world.parties[crewId].leader
            if nearby[leader] then add("join",crewId,"Join "..nearby[leader]) end
        end
    end
end

local function workshop(player,add)
    for _, name in sorted(Recipes) do
        local recipe = Recipes[name]
        if not player.tools[name] then
            local label = name.."  •  "..cost(recipe.cost)
            if recipe.requires then label ..= "  +  "..recipe.requires end
            add(if recipe.tool then "craft" else "process",name,label)
        end
    end
end

local function market(world,player,add)
    local id = player.island
    local stock = Market.list(world,id)
    for item in player.bag do stock[item] = Market.quote(world,id,item) end
    for _, item in sorted(stock) do
        local quote = stock[item]
        if quote.units > 0 then add("buy",item,"Buy "..item.."  •  "..quote.buy.." coins  •  "..quote.units.." left") end
        if player.bag[item] then add("sell",item,"Sell "..item.."  •  "..quote.sell.." coins") end
        if quote.units >= 2 then
            for _, dest in Chart.order do
                if player.visited[dest] and Sailing.edge(id,dest) then
                    add("ship",item.."/"..dest,"Ship 2 "..item.." to "..dest.."  •  1 coin")
                end
            end
        end
    end
end

function View.options(world,id,site,nearby)
    local player = world.players[id]
    local choices = {}
    local function add(action,arg,label)
        table.insert(choices,{action=action,arg=arg,label=label})
    end
    local key = site.key
    local island = Chart.islands[site.island]
    if key == "dock" then dock(world,player,id,nearby,add)
    elseif key == "bench" then workshop(player,add)
    elseif key == "market" then market(world,player,add)
    elseif key == "keeper" then
        add("talk",nil,"Speak to "..island.keeper)
        local task = Keeper.task(site.island)
        add("deliver",nil,task.hint.."  +"..task.reward.." coins")
    elseif key == "wild" then
        add("feed",nil,"Feed "..Wildlife.diet(site.island))
        add("tame",nil,"Tame after two meals")
    elseif key == "camp" then
        add("camp",nil,"Pitch Shelter  •  1 Timber")
        add("rest",nil,"Rest  •  1 Stew or Timber")
    elseif key == "mouth" then add("enter",nil,"Enter "..site.title)
    elseif key == "exit" then add("leave",nil,"Return to shore")
    elseif key == "hazard" then
        local cave = Chart.caves[site.island]
        add("clear",cave.method,cave.method.."  •  "..cave.gear)
    elseif key == "shore" then add("gather",nil,"Collect 2 Timber")
    elseif key == "grove" then add("gather",nil,"Gather "..Harvest.forage(island.biome))
    else add("mine",nil,"Mine "..site.title) end
    if key=="exit" then add("rope","hazard","Follow rope to the hazard") end
    if key=="hazard" then
        add("rope","deep","Cross to the deposit")
        add("rope","exit","Return to the entrance")
    end
    if key=="deep" then add("rope","hazard","Follow rope to the hazard") end
    return choices
end

function View.snapshot(world,id,now)
    local p = world.players[id]
    local island = Chart.islands[p.island]
    local task = Keeper.task(p.island)
    local objective = "Speak to "..island.keeper
    if p.quests[p.island] == "active" then objective = task.hint end
    objective = Navigation.nextObjective(p) or objective
    local chart = {}
    for _, name in Chart.order do
        if p.visited[name] or Sailing.edge(p.island,name) and Chart.routes[p.island.."/"..name] then
            table.insert(chart,{name=name,visited=p.visited[name] or false,done=p.quests[name]=="done"})
        end
    end
    return {place=p.island,region=island.region,weather=Survival.weather(p.island,now),
        hazard=Caves.hazard(p,now),
        cave=p.cave,objective=objective,items=cost(p.bag),tools=table.concat(sorted(p.tools),", "),
        coins=p.coins,seq=p.sequence,chart=chart,story=island.story,party=p.party,companion=p.companion}
end

return View
