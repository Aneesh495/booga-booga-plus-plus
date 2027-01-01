local Classic = require(if script then game.ReplicatedStorage.Classic else "../shared/Classic")
local Loadout = {}

function Loadout.read(data,items)
    local tools={}
    for _,slot in data.toolbar do
        if slot.name then table.insert(tools,slot.name) end
    end
    return {level=data.level,logs=Classic.count(data,"Log"),
        canCamp=Classic.canCraft(data,items,"Campfire"),
        canRaft=Classic.canCraft(data,items,"Raft"),toolbar=tools}
end

return Loadout
