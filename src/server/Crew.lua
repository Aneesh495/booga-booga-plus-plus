local Inventory = require(if script then script.Parent.Inventory else "./Inventory")
local Crew = {}

function Crew.create(world,player,_,_,_,actor)
    if player.party then return "IN_CREW" end
    local id = tostring(world.nextParty)
    world.nextParty += 1
    player.party = id
    world.parties[id] = {leader=actor,members={[actor]=true}}
    return "OK",id
end

function Crew.join(world,player,site,arg,_,actor,context)
    if player.party then return "IN_CREW" end
    local crew = world.parties[arg]
    if not crew or not context.nearby or not context.nearby[crew.leader] then return "NO_LEADER" end
    local size = 0
    for _ in crew.members do size += 1 end
    if size >= 4 then return "CREW_FULL" end
    crew.members[actor] = true
    player.party = arg
    return "OK",arg
end

function Crew.leave(world,player,_,_,_,actor)
    if not player.party then return "NO_CREW" end
    local id = player.party
    local crew = world.parties[id]
    if crew.leader == actor then
        for member in crew.members do world.players[member].party = false end
        world.parties[id] = nil
    else
        crew.members[actor] = nil
        player.party = false
    end
    return "OK",id
end

function Crew.give(world,player,site,arg,_,actor,context)
    if not player.party or not arg then return "NO_CREW" end
    local id, item = arg:match("^([^/]+)/([^/]+)$")
    local crew = world.parties[player.party]
    if not id or id == actor or not crew.members[id] or not context.nearby or not context.nearby[id] then
        return "NO_RECIPIENT"
    end
    local other = world.players[id]
    if other.island ~= site.island or other.cave then return "WRONG_ZONE" end
    local code = Inventory.exchange(player.bag,{[item]=1},{})
    if code ~= "OK" then return code end
    code = Inventory.exchange(other.bag,{}, {[item]=1})
    return code,id
end

return Crew
