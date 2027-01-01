-- Optional, local operator probe. It uses the client remotes and normal movement.
local Players = game:GetService("Players")
local Rep = game:GetService("ReplicatedStorage")
local Run = game:GetService("RunService")
assert(Run:IsStudio() and game.PlaceId==0,"LOCAL_ONLY")
local player = Players.LocalPlayer
local function waitFor(name,predicate,timeout)
    local start = os.clock()
    repeat
        local value=predicate()
        if value then return value end
        task.wait(.1)
    until os.clock()-start>timeout
    error("PROBE_TIMEOUT "..name)
end

local function main()
    local remote = Rep:WaitForChild("TideActions",20)
    local network = require(Rep:WaitForChild("Modules"):WaitForChild("Networker"))
    local gui = player:WaitForChild("PlayerGui")
    local latest,receipt
    remote.OnClientEvent:Connect(function(view,result)
        latest=view
        if result then receipt=result end
    end)
    waitFor("Lobby",function()
        local lobby = gui:FindFirstChild("SpawnGui")
        local journal=gui:FindFirstChild("TideJournal")
        return player.Character and player.Character.PrimaryPart and lobby and lobby.Enabled
            and journal and journal:FindFirstChild("Journal")
    end,30)
    task.wait(1)
    local prior=player.Character
    local first=network.fire("RequestData")
    assert(first.serializer==4 and first.inventory[1].quantity==2 and first.toolbar[1].name=="Rock","PROFILE")
    network.fire("SpawnFirst")
    local character=waitFor("Field",function()
        local current=player.Character
        return current~=prior and current and current.PrimaryPart and current.Parent and current
    end,15)
    task.wait(2)
    local body=character.PrimaryPart
    local humanoid=character:FindFirstChildOfClass("Humanoid")
    local origin=body.Position
    print("BB_PROBE_SPAWN",origin)
    local ray=RaycastParams.new()
    ray.FilterType=Enum.RaycastFilterType.Include
    ray.FilterDescendantsInstances={workspace.Terrain}
    local target
    for i=0,23 do
        local a=i*math.pi/12
        local probe=origin+Vector3.new(math.cos(a)*32,50,math.sin(a)*32)
        local ground=workspace:Raycast(probe,-Vector3.yAxis*100,ray)
        if ground and ground.Material~=Enum.Material.Water and (ground.Position-origin).Magnitude<45 then
            target=ground.Position
            break
        end
    end
    assert(target,"NO_SITE")
    network.fire("PlaceStructure","Campfire",CFrame.new(target),0)
    local camp=waitFor("Campfire",function()
        local fire=workspace.Deployables:FindFirstChild("Campfire")
        return fire and fire.PrimaryPart
    end,12)
    local deadline=os.clock()+20
    while (camp.Position-body.Position).Magnitude>8 and os.clock()<deadline do
        assert(player.Character==character,"RESPAWNED")
        humanoid:MoveTo(camp.Position)
        task.wait(.1)
    end
    print("BB_PROBE_RANGE",math.round((camp.Position-body.Position).Magnitude))
    local function send(req)
        receipt=nil
        remote:FireServer(req)
        local result=waitFor("Receipt",function() return receipt end,5)
        print("BB_PROBE_RECEIPT",req.seq,result.code,result.replay==true)
        assert(result.code=="OK",result.code)
        task.wait(.6)
        return result
    end
    local start={seq=1,site="Classic/fire",action="embark"}
    send(start)
    assert(latest.active and player:GetAttribute("AtSea"),"AT_SEA")
    assert(send(start).replay,"DUPLICATE")
    send({seq=2,site="Classic/return",action="return"})
    assert(not latest.active and not player:GetAttribute("AtSea"),"BACK")
    local after=network.fire("RequestData")
    assert(#after.inventory==0 and after.toolbar[1].name=="Rock","CLASSIC_LOADOUT")
    print("BB_PROBE_RETURN",math.round((camp.Position-body.Position).Magnitude),#after.inventory,after.toolbar[1].name)
end

local ok,err=pcall(main)
if not ok then warn("BB_PROBE_FAILED",err) end
