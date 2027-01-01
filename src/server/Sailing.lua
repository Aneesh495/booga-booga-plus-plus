local Chart = require(if script then game.ReplicatedStorage.Chart else "../shared/Chart")
local Sailing = {}

function Sailing.edge(origin, destination)
    local forward = Chart.routes[origin .. "/" .. destination]
    if forward then return forward, false end
    local reverse = Chart.routes[destination .. "/" .. origin]
    return reverse, true
end

function Sailing.sail(player, destination)
    if not Chart.islands[destination] then return "UNKNOWN_ISLAND" end
    local route, reverse = Sailing.edge(player.island, destination)
    if not route then return "NO_ROUTE" end
    if reverse and not player.visited[destination] then return "NO_ROUTE" end
    if not player.visited[destination] then
        if player.quests[player.island] ~= "done" then return "HELP_KEEPER" end
        if not player.tools[route.cargo] and not player.bag[route.cargo] then
            return "NEED " .. route.cargo
        end
        if route.vessel ~= "Skiff" and not player.tools[route.vessel] then
            return "NEED " .. route.vessel
        end
    end
    player.island = destination
    player.visited[destination] = true
    player.cave = false
    return "OK", route.passage
end

return Sailing
