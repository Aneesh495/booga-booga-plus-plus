local function module(name)
    if script then return require(script.Parent[name]) end
    return require("./" .. name)
end

local Sites = require(if script then game.ReplicatedStorage.Sites else "../shared/Sites")
local Tx = module("Transactions")
local Harvest = module("Harvest")
local Workshop = module("Workshop")
local Keeper = module("Keeper")

local Expedition = {sites=Sites.build()}
local handlers = {}
local Recipes = require(if script then game.ReplicatedStorage.Recipes else "../shared/Recipes")
local Sailing = module("Sailing")

function handlers.gather(world, player, site, _, now)
    return Harvest.take(world,player,site,now)
end
handlers.mine = handlers.gather

function handlers.craft(_, player, _, arg)
    if Recipes[arg] and not Recipes[arg].tool then return "USE_PROCESS" end
    return Workshop.make(player,arg)
end
function handlers.process(_, player, _, arg)
    if not Recipes[arg] or Recipes[arg].tool then return "NOT_PROCESSING" end
    return Workshop.make(player,arg)
end

function handlers.talk(_, player)
    return Keeper.talk(player)
end

function handlers.deliver(_, player)
    return Keeper.deliver(player)
end

function handlers.sail(_, player, _, arg)
    return Sailing.sail(player,arg)
end

local Caves = module("Caves")
handlers.enter = Caves.enter
handlers.leave = Caves.leave
handlers.clear = Caves.clear
handlers.rope = Caves.rope

local Market = module("Market")
handlers.buy = Market.buy
handlers.sell = Market.sell
handlers.ship = Market.ship

local Crew = module("Crew")
handlers.party = Crew.create
handlers.join = Crew.join
handlers.leaveParty = Crew.leave
handlers.give = Crew.give

local Wildlife = module("Wildlife")
handlers.feed = Wildlife.feed
handlers.tame = Wildlife.tame

local Survival = module("Survival")
handlers.camp = Survival.camp
handlers.rest = Survival.rest

handlers["return"] = function() return "OK", "Classic" end

function Expedition.apply(world,id,req,context)
    return Tx.run(world,id,req,function(draft,actor,request)
        local player = draft.players[actor]
        local action = request.action
        local needsArg = action=="craft" or action=="process" or action=="sail" or action=="clear"
            or action=="rope" or action=="buy" or action=="sell" or action=="ship"
            or action=="give" or action=="join"
        if needsArg ~= (request.arg~=nil) then return "INVALID_ARGUMENT" end
        if request.action == "embark" and request.site == "Classic/fire" then
            if not context.campfire or not context.alive or context.present then return "NO_FIRE" end
            player.cave = false
            return "OK",player.island
        end
        if request.action=="return" and request.site=="Classic/return" then
            if not context.alive or not context.present or player.cave then return "RETURN_UNAVAILABLE" end
            return "OK","Classic"
        end
        local site = Expedition.sites[request.site]
        if not site or site.island ~= player.island or site.cave ~= player.cave then
            return "WRONG_ZONE"
        end
        if not context.alive or not context.present then return "OFFLINE" end
        if type(context.now)~="number" or context.now<0 or context.now%1~=0 then return "INVALID_CLOCK" end
        if not context.distance or not (context.distance >= 0 and context.distance <= 14) then
            return "TOO_FAR"
        end
        if not table.find(site.actions,request.action) or not handlers[request.action] then
            return "WRONG_ACTION"
        end
        return handlers[request.action](draft,player,site,request.arg,context.now,actor,context)
    end)
end

return Expedition
