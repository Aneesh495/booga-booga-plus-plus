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

local profiles = {
    Surge={radius=9,period=6,active=3,damage=5},
    Thorns={radius=6,period=1,active=1,damage=3},
    ["Thin ice"]={radius=10,period=8,active=4,damage=6},
    Fumes={radius=14,period=10,active=7,damage=4},
    Glare={radius=12,period=9,active=2,damage=7},
    Updraft={radius=8,period=5,active=2,damage=4},
}

function Caves.hazard(player,now)
    local cave = Chart.caves[player.island]
    if not cave or not player.cave then return nil end
    local hazard = profiles[cave.hazard]
    local phase = now % hazard.period
    local cleared = player.discoveries[player.island.."/deep/pass"]
    local active = not cleared and phase < hazard.active
    return {name=cave.hazard,active=active,radius=hazard.radius,
        damage=if active then hazard.damage else 0,untilChange=if active then hazard.active-phase else hazard.period-phase}
end

function Caves.exposure(player, distance, now)
    if not player.cave or player.discoveries[player.island .. "/deep/pass"] then return 0 end
    local hazard = Caves.hazard(player,now or 0)
    if not hazard or distance > hazard.radius or not hazard.active then return 0 end
    local cave = Chart.caves[player.island]
    return if player.tools[cave.gear] then 1 else hazard.damage
end

return Caves
