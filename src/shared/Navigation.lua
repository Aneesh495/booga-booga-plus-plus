local Chart = require(if script then script.Parent.Chart else "./Chart")
local Navigation = {}

-- Reconstruct a safe path through already charted, adjacent ports.
function Navigation.path(visited,origin,target)
    if not visited[origin] or not visited[target] then return nil end
    local frontier={origin}
    local previous={[origin]=false}
    local index=1
    while index<=#frontier do
        local current=frontier[index]
        if current==target then
            local result={}
            while current do
                table.insert(result,1,current)
                current=previous[current]
            end
            return result
        end
        index+=1
        for _,candidate in Chart.order do
            if visited[candidate] and previous[candidate]==nil then
                local forward=Chart.routes[current.."/"..candidate]
                local backward=Chart.routes[candidate.."/"..current]
                if forward or backward then
                    previous[candidate]=current
                    table.insert(frontier,candidate)
                end
            end
        end
    end
    return nil
end

function Navigation.nextObjective(profile)
    if profile.cave then return "Reach the exit rope" end
    local here=profile.island
    if profile.quests[here]~="done" then return nil end
    if profile.bag.Beacon then return "The beacon is lit" end
    for _,id in Chart.order do
        if profile.quests[id]~="done" then
            if not profile.visited[id] then
                for _,route in Chart.routes do
                    if route.to==id and profile.visited[route.from] then
                        local path=Navigation.path(profile.visited,here,route.from)
                        if path and #path>1 then return "Sail to "..path[2].." to reach "..id end
                        if path then return "Cross "..route.passage.." to "..id end
                    end
                end
            else
                local path=Navigation.path(profile.visited,here,id)
                if path and #path>1 then return "Sail to "..path[2].." to reach "..id end
            end
        end
    end
    return "Visit the harbor"
end

return Navigation
