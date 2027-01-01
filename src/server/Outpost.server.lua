local Players = game:GetService("Players")
local Rep = game:GetService("ReplicatedStorage")
local Run = game:GetService("RunService")
local SSS = game:GetService("ServerScriptService")
local Storage = require(SSS.Storage)
local Backend = require(SSS.Backend)
local Expedition = require(SSS.Expedition)
local Landscape = require(SSS.Landscape)
local Bridge = require(SSS.Bridge)
local View = require(SSS.JournalView)
local Market = require(SSS.Market)
local Caves = require(SSS.Caves)
local Survival = require(SSS.Survival)
local Sailing = require(SSS.Sailing)
local Tx = require(SSS.Transactions)

require(SSS.Catalog).validate()
local options = Backend.localOptions()
local data, leases = Backend.open(options,game)
local db = Storage.open(data,leases,options.shard,game:GetService("HttpService"):GenerateGUID(false),os.time)
assert(db:attach()=="OK")
local anchors = Landscape.build(Expedition.sites)
local Props = require(SSS.Props).new(anchors)
local remote = Instance.new("RemoteEvent")
remote.Name = "TideActions"
remote.Parent = Rep
local last = {}

local function idOf(player)
    return tostring(player.UserId)
end

local function character(player)
    local char = player.Character
    local human = char and char:FindFirstChildOfClass("Humanoid")
    local root = char and char.PrimaryPart
    if root and human and human.Health>0 and char:IsDescendantOf(workspace.Characters) then
        return root, human
    end
end

local function nearby(player,root)
    local result = {}
    for _, other in Players:GetPlayers() do
        local target = character(other)
        if other~=player and target and db.world.players[idOf(other)] and Bridge.active(other)
            and (target.Position-root.Position).Magnitude<=14 then
            result[idOf(other)] = other.DisplayName
        end
    end
    return result
end

local function publish(player,receipt,selected)
    local id = idOf(player)
    local p = db.world.players[id]
    if not p or player.Parent ~= Players then return end
    local snapshot = View.snapshot(db.world,id,os.time())
    snapshot.active = Bridge.active(player)
    local profile = _G.Profiles and _G.Profiles[player]
    if profile and profile.Data.dataReady then
        snapshot.classic = require(SSS.Loadout).read(profile.Data,require(Rep.Modules.ItemData))
    end
    Props:sync(player,p,snapshot.active)
    snapshot.sailing = Bridge.busy(player)
    local root = character(player)
    local site = selected and Expedition.sites[selected]
    if site and root and snapshot.active and not snapshot.sailing and p.island == site.island
        and p.cave == site.cave and (root.Position-anchors[selected].Position).Magnitude<=14 then
        snapshot.site = selected
        snapshot.title = site.title
        snapshot.choices = View.options(db.world,id,site,nearby(player,root))
    end
    remote:FireClient(player,snapshot,receipt)
end

local function join(player)
    local receipt = db:join(idOf(player))
    if not receipt then return end
    player.CharacterRemoving:Connect(function() Bridge.reset(player) end)
    player.CharacterAdded:Connect(function() publish(player) end)
    publish(player)
end

Players.PlayerAdded:Connect(join)
Players.PlayerRemoving:Connect(function(player)
    last[player] = nil
    Bridge.reset(player)
    Props:remove(player)
end)
for _, player in Players:GetPlayers() do join(player) end

local function apply(player,request)
    local id = idOf(player)
    local p = db.world.players[id]
    local root, human = character(player)
    if not p or not root then return {code="OFFLINE"} end
    if Bridge.busy(player) then return {code="SAILING"} end
    local anchor = anchors[request.site]
    local context = {
        alive=true, present=Bridge.active(player), now=os.time(),
        distance=anchor and (root.Position-anchor.Position).Magnitude,
        nearby=nearby(player,root),
        campfire=request.site=="Classic/fire" and Bridge.fire(player,root),
    }
    local receipt = db:act(id,request,function(w,actor,r)
        return Expedition.apply(w,actor,r,context)
    end)
    if receipt.code~="OK" or receipt.replay then return receipt end
    local current = db.world.players[id]
    local action = request.action
    local prefix = current.island.."/"
    if action=="embark" or action=="return" then
        Bridge.transition(player,action,anchors[prefix.."dock"])
    elseif action=="enter" or action=="leave" then
        Bridge.transition(player,action,anchors[prefix..(if action=="enter" then "exit" else "mouth")])
    elseif action=="rope" then
        Bridge.transition(player,action,anchors[prefix..receipt.detail])
    elseif action=="sail" then
        local route = Sailing.edge(p.island,current.island)
        Bridge.cross(player,anchors[prefix.."dock"],route.seconds,current.vessel,function()
            publish(player,{code="ARRIVED",detail=current.island})
        end)
    elseif action=="rest" then
        human.Health = math.min(human.MaxHealth,human.Health+receipt.detail)
    elseif action=="give" then
        for _, other in Players:GetPlayers() do
            if idOf(other)==receipt.detail then publish(other) end
        end
    end
    print("BB_ACTION",request.seq,request.site,request.action,receipt.code,current.island,current.cave)
    return receipt
end

remote.OnServerEvent:Connect(function(player,request)
    if os.clock()-(last[player] or -1)<.12 then return end
    last[player] = os.clock()
    if request=="sync" then
        publish(player)
    elseif Tx.validate(request) then
        local receipt = apply(player,request)
        if receipt.code~="OK" then
            print("BB_REJECT",request.seq,request.site,request.action,receipt.code)
        elseif receipt.replay then
            print("BB_DUPLICATE",request.seq,request.site,request.action)
        end
        publish(player,receipt,request.site)
    else
        publish(player,{code="BAD_REQUEST"})
    end
end)

for id, anchor in anchors do
    anchor.ProximityPrompt.Triggered:Connect(function(player) publish(player,nil,id) end)
end

task.spawn(function()
    while task.wait(15) do
        if not db:renew() then warn("BB_LEASE_LOST") end
    end
end)

task.spawn(function()
    while task.wait(.25) do
        Props:update()
    end
end)

task.spawn(function()
    while task.wait(3) do
        local now = os.time()
        if next(db.world.shipments) then
            db:commit(function(w)
                local count = Market.arrive(w,now)
                w.revision += count
                return w,count
            end)
        end
        for _,player in Players:GetPlayers() do
            if Bridge.active(player) and not Bridge.busy(player) then
                local root, human = character(player)
                local p = db.world.players[idOf(player)]
                if root and p then
                    local damage = Survival.exposure(p,now)
                    if p.cave then
                        local hazard = anchors[p.island.."/hazard"]
                        damage = Caves.exposure(p,(hazard.Position-root.Position).Magnitude,now)
                    end
                    if damage>0 then human:TakeDamage(damage) end
                end
            end
        end
    end
end)
print("BB_OUTPOST",#require(Rep.Chart).order,db.world.version)
