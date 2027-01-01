local Chart = require(if script then game.ReplicatedStorage.Chart else "../shared/Chart")
local Caves = {}

function Caves.enter(_, player)
    local cave = Chart.caves[player.island]
    if not cave then return "NO_CAVE" end
    player.cave = true
    player.discoveries[player.island .. "/mouth"] = true
    return "OK", cave.hazard
end

function Caves.leave(_, player)
    player.cave = false
    return "OK", "Daylight"
end

function Caves.clear(_, player, site, method)
    local cave = Chart.caves[site.island]
    if not cave or method ~= cave.method then return "WRONG_METHOD" end
    if not player.tools[cave.gear] then return "NEED " .. cave.gear end
    local key = site.island .. "/deep/pass"
    if player.discoveries[key] then return "CLEARED" end
    player.discoveries[key] = true
    return "OK", cave.vein
end

function Caves.rope(_,player,site,destination)
    local key = site.key
    if key=="exit" and destination=="hazard" then return "OK","hazard" end
    if key=="hazard" and destination=="exit" then return "OK","exit" end
    if key=="deep" and destination=="hazard" then return "OK","hazard" end
    if key=="hazard" and destination=="deep" then
        if not player.discoveries[site.island.."/deep/pass"] then return "CLEAR_HAZARD" end
        return "OK","deep"
    end
    return "WRONG_ROPE"
end

function Caves.exposure(player, distance)
    if not player.cave or player.discoveries[player.island .. "/deep/pass"] then return 0 end
    if distance > 10 then return 0 end
    local cave = Chart.caves[player.island]
    return if player.tools[cave.gear] then 1 else 5
end

return Caves
