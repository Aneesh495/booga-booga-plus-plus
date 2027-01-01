local Rep = game:GetService("ReplicatedStorage")
local SSS = game:GetService("ServerScriptService")
local Bridge = {}
local returns = {}
local traveling = {}

function Bridge.active(player)
    return returns[player] ~= nil
end

function Bridge.busy(player)
    return traveling[player] ~= nil
end

function Bridge.reset(player)
    returns[player] = nil
    traveling[player] = nil
    player:SetAttribute("AtSea",false)
end

function Bridge.fire(player,root)
    local profile = _G.Profiles and _G.Profiles[player]
    if not profile or not profile.Data.hasSpawned or not profile.Data.dataReady then
        print("BB_FIRE_CHECK","PROFILE_PENDING")
        return false
    end
    local closest = math.huge
    for part, info in _G.worldStructures or {} do
        if info.owner == player and info.name == "Campfire" and part.Parent == workspace.Deployables
            and part.PrimaryPart then
            closest = math.min(closest,(part.PrimaryPart.Position-root.Position).Magnitude)
            if closest<=14 then return true end
        end
    end
    print("BB_FIRE_CHECK","CAMP_RANGE",math.round(closest))
    return false
end

function Bridge.move(player,cf)
    local character = player.Character
    if not character or not character.PrimaryPart then return end
    local body = character.PrimaryPart
    body.AssemblyLinearVelocity = Vector3.zero
    body.AssemblyAngularVelocity = Vector3.zero
    SSS.AntiCheat.Teleport:Fire(player,cf)
end

local function boat(root, kind)
    local model = Instance.new("Model")
    model.Name = kind
    local hull = Instance.new("Part")
    hull.Anchored = true
    hull.CanCollide = false
    hull.Size = Vector3.new(7,1,14)
    hull.Color = Color3.fromRGB(126,67,36)
    hull.Material = Enum.Material.WoodPlanks
    hull.CFrame = root.CFrame*CFrame.new(0,-3,0)
    hull.Parent = model
    model.PrimaryPart = hull
    local mast = Instance.new("Part")
    mast.Anchored = true
    mast.CanCollide = false
    mast.Size = Vector3.new(.4,10,.4)
    mast.Color = hull.Color
    mast.CFrame = hull.CFrame*CFrame.new(0,5,-3)
    mast.Parent = model
    local sail = mast:Clone()
    sail.Size = Vector3.new(6,6,.2)
    sail.Color = Color3.fromRGB(249,221,159)
    sail.CFrame = mast.CFrame*CFrame.new(0,1,0)
    sail.Parent = model
    model.Parent = workspace.Tidewatch
    return model
end

function Bridge.cross(player,anchor,seconds,kind,done)
    local char = player.Character
    local root = char and char.PrimaryPart
    if not root then return end
    local arrival = CFrame.new(anchor.Position+Vector3.yAxis*4)
    local craft = boat(root,kind)
    local start = root.Position
    traveling[player] = craft
    root.Anchored = true
    task.spawn(function()
        local begin = os.clock()
        while traveling[player]==craft and player.Character==char and char.Parent and char.Humanoid.Health>0 do
            local fraction = math.min(1,(os.clock()-begin)/seconds)
            local pos = start:Lerp(arrival.Position,fraction) + Vector3.yAxis*math.sin(fraction*math.pi)*4
            local cf = CFrame.lookAt(pos,pos+Vector3.new(arrival.X-start.X,0,arrival.Z-start.Z))
            craft:PivotTo(cf*CFrame.new(0,-3,0))
            Bridge.move(player,cf)
            if fraction >= 1 then break end
            task.wait(.1)
        end
        craft:Destroy()
        if root.Parent then root.Anchored=false end
        if traveling[player]==craft then
            traveling[player]=nil
            if player.Character==char and char.Parent then
                Bridge.move(player,arrival)
                done()
            end
        end
    end)
end

function Bridge.transition(player,action,anchor)
    if action=="embark" then
        returns[player]=player.Character.PrimaryPart.CFrame
        player:SetAttribute("AtSea",true)
    elseif action=="return" then
        local destination = returns[player]
        Bridge.reset(player)
        Bridge.move(player,destination)
        return
    end
    Bridge.move(player,CFrame.new(anchor.Position+Vector3.yAxis*4))
end

return Bridge
