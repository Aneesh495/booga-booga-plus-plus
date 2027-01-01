local Rep = game:GetService("ReplicatedStorage")
local Chart = require(Rep.Chart)
local Sites = require(Rep.Sites)
local Landscape = {}
local Models = require(script.Parent.Models)
local palette = {
    marsh={99,142,94}, reef={223,195,145}, forest={64,112,76}, highland={141,158,125},
    tundra={212,234,241}, volcanic={97,83,86}, desert={234,171,94}, mangrove={80,128,112},
}
local materials = {tundra=Enum.Material.Snow, volcanic=Enum.Material.Basalt,
    reef=Enum.Material.Sand, desert=Enum.Material.Sand}
local stone = Color3.fromRGB(81,94,105)
local timber = Color3.fromRGB(110,69,39)

local function block(parent,name,size,cf,color,material)
    local part = Instance.new("Part")
    part.Name = name
    part.Anchored = true
    part.Size = size
    part.CFrame = cf
    part.Color = color
    part.Material = material or Enum.Material.SmoothPlastic
    part.TopSurface = Enum.SurfaceType.Smooth
    part.BottomSurface = Enum.SurfaceType.Smooth
    part.Parent = parent
    return part
end

local function shore(folder,island)
    local base = Vector3.new(6000+island.x,0,6000+island.z)
    local tint = Color3.fromRGB(table.unpack(palette[island.biome]))
    local material = materials[island.biome] or Enum.Material.Grass
    local noise = Random.new(Chart.seed+island.x*47+island.z*17)
    local terrain = workspace.Terrain
    terrain:FillBlock(CFrame.new(base-Vector3.yAxis*8),Vector3.new(104,24,104),Enum.Material.Rock)
    terrain:FillBlock(CFrame.new(base+Vector3.yAxis*6),Vector3.new(96,4,96),material)
    for angle = 0, 15 do
        local a = angle*math.pi/8
        local radial = Vector3.new(math.sin(a),0,math.cos(a))
        local center = base + radial*54
        local height = noise:NextInteger(3,9)
        terrain:FillBlock(CFrame.new(center),Vector3.new(21,2*height,21),Enum.Material.Sand)
        if angle ~= 8 then
            local size = Vector3.new(8,noise:NextInteger(6,14),7)
            block(folder,"Outcrop",size,CFrame.new(center+Vector3.yAxis*height)*CFrame.Angles(0,a,0),stone,Enum.Material.Slate)
        end
    end
    for i = 1, 14 do
        local x = noise:NextInteger(-44,44)
        local z = noise:NextInteger(32,44)
        local root = CFrame.new(base+Vector3.new(x,11,z))
        block(folder,"Stem",Vector3.new(1,7,1),root,timber,Enum.Material.Wood)
        local crown = block(folder,"Crown",Vector3.new(7,7,7),root*CFrame.new(0,6,0),tint,material)
        crown.Shape = Enum.PartType.Ball
        crown.CanCollide = false
        crown:SetAttribute("Detail",true)
    end
    local dock = CFrame.new(base+Vector3.new(0,8,-50))
    block(folder,"Jetty",Vector3.new(12,1,26),dock,timber,Enum.Material.WoodPlanks)
    for _, side in {-5,5} do
        for z = -10,10,10 do
            block(folder,"Mooring",Vector3.new(1,4,1),dock*CFrame.new(side,2,z),timber)
        end
    end
end

local function tunnel(folder,island)
    local base = CFrame.new(6000+island.x,-100,6000+island.z)
    local tint = Color3.fromRGB(table.unpack(palette[island.biome]))
    block(folder,"Cave floor",Vector3.new(26,2,64),base*CFrame.new(0,-1,0),stone,Enum.Material.Rock)
    block(folder,"Ceiling",Vector3.new(26,2,64),base*CFrame.new(0,17,0),stone,Enum.Material.Rock)
    for _, x in {-13,13} do
        block(folder,"Wall",Vector3.new(2,18,64),base*CFrame.new(x,8,0),stone,Enum.Material.Slate)
        for z = -28,28,8 do
            local lamp = block(folder,"Crystal",Vector3.new(1,4,1),base*CFrame.new(x*.87,6,z)*CFrame.Angles(0,0,x*.03),tint,Enum.Material.Neon)
            local light = Instance.new("PointLight")
            light.Range = 16
            light.Brightness = .9
            light.Color = tint
            light.Parent = lamp
        end
    end
    for _, z in {-32,32} do
        block(folder,"End",Vector3.new(26,18,2),base*CFrame.new(0,8,z),stone,Enum.Material.Rock)
    end
end

local function mark(folder,site)
    local x,y,z = Sites.position(site)
    local anchor = block(folder,site.key,Vector3.new(4,1,4),CFrame.new(x,y+1,z),Color3.fromRGB(228,184,98))
    anchor:SetAttribute("TideSite",site.id)
    anchor.CanCollide = false
    local prompt = Instance.new("ProximityPrompt")
    prompt.ActionText = "Inspect"
    prompt.ObjectText = site.title
    prompt.MaxActivationDistance = 12
    prompt.RequiresLineOfSight = false
    prompt.KeyboardKeyCode = Enum.KeyCode.F
    prompt.Parent = anchor
    return anchor
end

function Landscape.build(sites)
    local root = Instance.new("Folder")
    root.Name = "Tidewatch"
    root.Parent = workspace
    workspace.Terrain:FillBlock(CFrame.new(6300,-16,6220),Vector3.new(1400,32,1100),Enum.Material.Water)
    local anchors, folders = {}, {}
    for _, id in Chart.order do
        local folder = Instance.new("Folder")
        folder.Name = id
        folder.Parent = root
        folders[id] = folder
        local island = Chart.islands[id]
        shore(folder,island)
        if Chart.caves[id] then tunnel(folder,island) end
    end
    for key, site in sites do
        local marker = mark(folders[site.island],site)
        anchors[key] = marker
        Models.decorate(marker,site,Chart.islands[site.island],Chart.caves[site.island])
    end
    return anchors
end

return Landscape
