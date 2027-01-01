local Guard = {}
local used = setmetatable({}, {__mode="k"})
local items
if script then items = require(game.ReplicatedStorage.Modules.ItemData) end

local function bounded(n,max)
    return type(n)=="number" and n>=1 and n<=max and n%1==0
end

function Guard.validate(name,catalog,...)
    local first,second,third,fourth = ...
    local item = catalog[first]
    if name == "SpawnFirst" then return first==nil end
    if name == "CraftItem" then
        return type(first)=="string" and item and item.recipe and not item.deployable
    end
    if name == "PlaceStructure" then
        if not item or not item.deployable or typeof(second)~="CFrame" then return false end
        for _,component in {second:GetComponents()} do
            if not (math.abs(component)<32000) then return false end
        end
        return type(third)=="number" and math.abs(third)<=3600
    end
    if name=="SubmitTrade" then
        return item and item.itemType=="object" and bounded(second,100)
            and bounded(third,1000000) and (fourth=="sell" or fourth=="buy")
    end
    if name=="AcceptTrade" then return type(first)=="string" and #first<=64 end
    return false
end

function Guard.once(player,token,callback,...)
    if type(token)~="string" or #token>64 or #token<12 then return "BAD_TOKEN" end
    local ids = used[player]
    if not ids then
        ids = {seen={},order={}}
        used[player] = ids
    end
    if ids.seen[token] then return "DUPLICATE" end
    ids.seen[token] = true
    table.insert(ids.order,token)
    if #ids.order>128 then ids.seen[table.remove(ids.order,1)]=nil end
    local ok = pcall(callback,player,...)
    return if ok then "HANDLED" else "CLASSIC_ERROR"
end

function Guard.dispatch(player,name,callback,token,...)
    local profile = _G.Profiles and _G.Profiles[player]
    local char = player.Character
    if not profile or not profile.Data.dataReady or not char or not char.PrimaryPart
        or not char:FindFirstChildOfClass("Humanoid") or char.Humanoid.Health<=0 then return end
    if name~="SpawnFirst" and (not profile.Data.hasSpawned or player:GetAttribute("AtSea")) then return end
    if not Guard.validate(name,items,...) then return end
    local status = Guard.once(player,token,callback,...)
    if status=="CLASSIC_ERROR" then warn("BB_CLASSIC_ERROR",name) end
end

return Guard
