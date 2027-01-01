local Props = {}
Props.__index = Props

function Props.new(anchors)
    return setmetatable({anchors=anchors, entourage={},camps={}},Props)
end

function Props:remove(player)
    for _, list in {self.entourage,self.camps} do
        if list[player] then
            list[player]:Destroy()
            list[player] = nil
        end
    end
end

local function tent(anchor,player)
    local model=Instance.new("Model")
    model.Name="Shelter"
    model:SetAttribute("Owner",player.UserId)
    for _, side in {-1,1} do
        local cloth=Instance.new("Part")
        cloth.Size=Vector3.new(5,.3,6)
        cloth.Anchored=true
        cloth.CanCollide=false
        cloth.Material=Enum.Material.Fabric
        cloth.Color=Color3.fromRGB(181,103,68)
        cloth.CFrame=anchor.CFrame*CFrame.new(side*1.6,1,5)*CFrame.Angles(0,0,-side*.8)
        cloth.Parent=model
    end
    model.Parent=anchor
    return model
end

local function companion(marker)
    local model = Instance.new("Model")
    model.Name="Companion"
    for _, child in marker:GetChildren() do
        if child:IsA("BasePart") then child:Clone().Parent=model end
    end
    model.Parent=workspace.Tidewatch
    return model
end

function Props:sync(player,profile,active)
    if not active then
        self:remove(player)
        return
    end
    local camp=self.camps[player]
    if camp and camp.Parent~=self.anchors[profile.camp] then
        camp:Destroy()
        self.camps[player]=nil
    end
    if profile.camp and not self.camps[player] then
        self.camps[player]=tent(self.anchors[profile.camp],player)
    end
    local pet = self.entourage[player]
    if pet and pet:GetAttribute("Origin")~=profile.companion then
        pet:Destroy()
        self.entourage[player]=nil
    end
    if profile.companion and not self.entourage[player] then
        local model = companion(self.anchors[profile.companion])
        model:SetAttribute("Origin",profile.companion)
        self.entourage[player]=model
    end
end

function Props:update()
    for player, model in self.entourage do
        local char=player.Character
        local root=char and char.PrimaryPart
        if root then
            local target=root.CFrame*CFrame.new(3,-1,3)
            local current=model:GetPivot()
            if (current.Position-target.Position).Magnitude>20 then
                model:PivotTo(target)
            else
                model:PivotTo(current:Lerp(target,.65))
            end
        end
    end
end

return Props
