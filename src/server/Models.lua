local Models = {}
local dark = Color3.fromRGB(43,36,38)
local linen = Color3.fromRGB(236,216,157)
local wood = Color3.fromRGB(134,84,48)
local ores = {
    Copper={192,113,75}, Tin={175,193,198}, Iron={112,121,137}, Silver={185,216,239},
    Gold={245,197,56}, Pearl={227,212,230}, Amber={224,155,61}, Chime={92,195,227},
    Obsidian={69,49,87}, Quartz={233,173,177}, Coral={242,113,94},
}

local function piece(root, size, frame, tint, shape, material)
    local part = Instance.new("Part")
    part.Size = size
    part.CFrame = root.CFrame * frame
    part.Color = tint
    part.Material = material or Enum.Material.SmoothPlastic
    part.Anchored = true
    part.CanCollide = false
    part.CanTouch = false
    part.CanQuery = false
    part.CastShadow = false
    if shape then
        local mesh = Instance.new("SpecialMesh")
        mesh.MeshType = shape
        mesh.Parent = part
    end
    part.Parent = root
    return part
end

local function person(root,biome)
    local coat = if biome=="tundra" then Color3.fromRGB(89,127,174) else Color3.fromRGB(48,118,111)
    piece(root,Vector3.new(2,3,1),CFrame.new(0,1,0),coat)
    piece(root,Vector3.new(1.6,1.5,1.5),CFrame.new(0,3.2,0),Color3.fromRGB(181,113,72),Enum.MeshType.Head)
    piece(root,Vector3.new(2.3,.4,2.3),CFrame.new(0,4,0),linen,Enum.MeshType.Sphere)
    piece(root,Vector3.new(1.6,1,1.6),CFrame.new(0,4.5,0),linen,Enum.MeshType.Sphere)
    for _,sign in {-1,1} do
        piece(root,Vector3.new(.6,2,.7),CFrame.new(sign*1.25,1,0),coat)
        piece(root,Vector3.new(.7,1.1,.8),CFrame.new(sign*.6,-.8,0),wood)
        piece(root,Vector3.new(.18,.22,.12),CFrame.new(sign*.32,3.2,-.75),dark)
    end
    piece(root,Vector3.new(2.1,.3,1.1),CFrame.new(0,.2,0),wood)
end

local function creature(root,island)
    local species = island.animal
    local tint = if island.biome=="tundra" then linen else Color3.fromRGB(184,132,85)
    local shell = species=="Shellback" or species=="Tide crab"
    local flier = species=="Kite" or species=="Ember tern"
    local body = Vector3.new(2,1.3,2.6)
    piece(root,body,CFrame.new(0,1,0),tint,Enum.MeshType.Sphere)
    piece(root,Vector3.new(1.4,1.3,1.4),CFrame.new(0,1.6,-1.2),tint,Enum.MeshType.Sphere)
    for _,sign in {-1,1} do
        piece(root,Vector3.new(.26,.26,.26),CFrame.new(sign*.4,1.75,-1.72),dark,Enum.MeshType.Sphere)
        if flier then
            piece(root,Vector3.new(2,.2,1.3),CFrame.new(sign*1.45,1.4,0)*CFrame.Angles(0,0,sign*.3),linen,Enum.MeshType.Sphere)
        elseif shell then
            piece(root,Vector3.new(.8,.8,.8),CFrame.new(sign*1,1,-1.6),wood,Enum.MeshType.Sphere)
        else
            local height = if species=="Reed hare" then 1.8 else .8
            piece(root,Vector3.new(.45,height,.4),CFrame.new(sign*.5,2.5,-1.1),tint,Enum.MeshType.Sphere)
        end
        for _,endZ in {-1,1} do
            piece(root,Vector3.new(.33,.85,.42),CFrame.new(sign*.65,.15,endZ*.7),dark)
        end
    end
    if shell then
        piece(root,Vector3.new(2.6,1.4,3.1),CFrame.new(0,1.6,.4),wood,Enum.MeshType.Sphere)
    end
end

local function crystals(root,name)
    local tint = Color3.fromRGB(table.unpack(ores[name]))
    for n = 1,5 do
        local a = n*2.4
        local offset = CFrame.new(math.cos(a),.35,math.sin(a))
        local tilt = CFrame.Angles(.3*math.cos(a),a,.3*math.sin(a))
        piece(root,Vector3.new(.9,2+n*.42,.8),offset*tilt,tint,Enum.MeshType.Wedge,Enum.Material.Glass)
    end
end

function Models.decorate(marker,site,island,cave)
    local key = site.key
    if key=="keeper" then person(marker,island.biome)
    elseif key=="wild" then creature(marker,island)
    elseif key=="vein" then crystals(marker,island.ore)
    elseif key=="deep" then crystals(marker,cave.vein)
    elseif key=="bench" or key=="market" then
        piece(marker,Vector3.new(5,.6,2.8),CFrame.new(0,1,0),wood,nil,Enum.Material.WoodPlanks)
        for _,sign in {-1,1} do
            piece(marker,Vector3.new(.45,2,.5),CFrame.new(sign*2,0,0),wood)
        end
        if key=="market" then
            piece(marker,Vector3.new(6,.25,4),CFrame.new(0,4,0)*CFrame.Angles(.15,0,0),linen)
        end
    elseif key=="shore" then
        for n=1,3 do
            piece(marker,Vector3.new(3.6,.55,.55),CFrame.new(0,.45,n*.8-1.6),wood,Enum.MeshType.Cylinder)
        end
    elseif key=="grove" then
        for n=1,6 do
            local angle=n*math.pi/3
            piece(marker,Vector3.new(.35,2.5,.3),CFrame.new(math.cos(angle),.4,math.sin(angle))*CFrame.Angles(.2,angle,.3),
                Color3.fromRGB(77,146,88),Enum.MeshType.Sphere)
        end
    elseif key=="hazard" then
        local amber=Color3.fromRGB(255,156,54)
        for _,x in {-5,5} do
            piece(marker,Vector3.new(.45,5,.45),CFrame.new(x,1.5,0),wood)
        end
        for i=1,2 do
            piece(marker,Vector3.new(10,.18,.18),CFrame.new(0,i,0),amber,nil,Enum.Material.Neon)
        end
    end
end

return Models
