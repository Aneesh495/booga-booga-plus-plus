-- Only the local place uses this adapter. Classic still owns character creation.
local Players = game:GetService("Players")
local Rep = game:GetService("ReplicatedStorage")
local Network = require(Rep.Modules.Networker)
local default = require(script.Parent.Server_Data_Handler.DefaultData)
local Migration = require(script.Parent.Migration)
local Catalog = require(Rep.Modules.ItemData)
local saved = {}
local profiles = {}

local function copy(value)
    if type(value) ~= "table" then
        return value
    end
    local result = {}
    for key, item in value do
        result[key] = copy(item)
    end
    return result
end

local function lookup(player)
    while player.Parent == Players and not profiles[player] do
        task.wait()
    end
    local profile = profiles[player]
    return profile and profile.Data
end

local function join(player)
    if profiles[player] then return end
    local raw = saved[player.UserId] or copy(default)
    local snapshot = Migration.import(raw,Catalog)
    local data = Migration.restore(snapshot,Catalog)
    assert(#data.inventory==#raw.inventory and #data.toolbar==#raw.toolbar,"CLASSIC_ROUNDTRIP")
    print("BB_MIGRATION",data.serializer,snapshot.layout,#data.inventory,#data.toolbar)
    data.dataReady = false
    data.hasSpawned = false
    data.lastCombat = 0
    profiles[player] = {Data = data}
    player:SetAttribute("TideReady",true)
    local ready = Instance.new("BindableEvent")
    ready.Name = "DataReady"
    ready.Parent = player
    print("BB_PROFILE", data.serializer, data.level, data.inventory[1] and data.inventory[1].name)
end

local function leave(player)
    local profile = profiles[player]
    if profile then
        saved[player.UserId] = profile.Data
        profiles[player] = nil
    end
end

return function()
    assert(game:GetService("RunService"):IsStudio() and game.PlaceId == 0, "LOCAL_STUDIO_ONLY")
    _G.Profiles = profiles
    script.Parent.Server_Data_Handler.GetData.OnInvoke = lookup
    Network.bind("RequestData", lookup)
    Players.PlayerAdded:Connect(join)
    Players.PlayerRemoving:Connect(leave)
    for _, player in Players:GetPlayers() do
        join(player)
    end
end
