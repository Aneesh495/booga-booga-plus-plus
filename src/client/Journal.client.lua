local player = game:GetService("Players").LocalPlayer
local gui = player:WaitForChild("PlayerGui")
local journal = Instance.new("ScreenGui")
journal.Name = "TideJournal"
journal.ResetOnSpawn = false
journal.DisplayOrder = 10
journal.Parent = gui

local Remote = game:GetService("ReplicatedStorage"):WaitForChild("TideActions")
local SoundCue = require(script.Parent:WaitForChild("SoundCue"))
local Input = game:GetService("UserInputService")
local state, pending
local contrast, large, calm = false,false,false
local panel = Instance.new("Frame")
panel.Name = "Journal"
panel.AnchorPoint = Vector2.new(1,0)
panel.Position = UDim2.new(1,-12,0,66)
panel.Size = UDim2.new(.36,0,.72,0)
panel.BackgroundColor3 = Color3.fromRGB(21,45,47)
panel.Visible = false
panel.Parent = journal
local limit = Instance.new("UISizeConstraint",panel)
limit.MinSize = Vector2.new(276,220)
limit.MaxSize = Vector2.new(480,700)
Instance.new("UICorner",panel).CornerRadius = UDim.new(0,10)

local function text(parent, content, height, fn)
    local node = Instance.new(if fn then "TextButton" else "TextLabel")
    node.Size = UDim2.new(1,-12,0,height)
    node.Text = content
    node.TextColor3 = Color3.fromRGB(255,247,219)
    node.Font = if fn then Enum.Font.GothamMedium else Enum.Font.Gotham
    node.TextSize = if large then 19 else 15
    node.TextWrapped = true
    node.BackgroundColor3 = Color3.fromRGB(46,86,82)
    node.BackgroundTransparency = if fn then 0 else 1
    if fn then
        node.Activated:Connect(fn)
        Instance.new("UICorner",node).CornerRadius = UDim.new(0,6)
    end
    node.Parent = parent
    return node
end

local header = text(panel,"Tidewatch",38,function() panel.Visible=false end)
header.Position = UDim2.fromOffset(6,6)
local list = Instance.new("ScrollingFrame")
list.Size = UDim2.new(1,-12,1,-54)
list.Position = UDim2.fromOffset(6,50)
list.ScrollBarThickness = 6
list.BackgroundTransparency = 1
list.AutomaticCanvasSize = Enum.AutomaticSize.Y
list.CanvasSize = UDim2.new()
list.Parent = panel
local stack = Instance.new("UIListLayout",list)
stack.Padding = UDim.new(0,5)
stack.SortOrder = Enum.SortOrder.LayoutOrder
local signal = Instance.new("TextButton")
signal.Size = UDim2.fromOffset(224, 42)
signal.Position = UDim2.new(1, -236, 0, 60)
signal.BackgroundColor3 = Color3.fromRGB(23, 52, 55)
signal.TextColor3 = Color3.fromRGB(253, 224, 158)
signal.Font = Enum.Font.GothamBold
signal.TextSize = 16
signal.Text = "Tidewatch  •  Journal"
signal.Parent = journal
Instance.new("UICorner", signal).CornerRadius = UDim.new(0, 8)

local Display = require(script.Parent:WaitForChild("Display"))
local notice = ""
local function send(site,action,arg)
    if not state or pending then return end
    pending = {site=site,action=action,arg=arg,seq=state.seq+1}
    Remote:FireServer(pending)
    local sent = pending
    task.delay(3,function()
        if pending == sent then
            notice = "No receipt. Check connection and retry."
            Remote:FireServer(sent)
            pending = nil
        end
    end)
end

local function render()
    for _,child in list:GetChildren() do
        if child:IsA("GuiObject") then child:Destroy() end
    end
    local order = 0
    local function row(content,height,fn)
        order += 1
        local node = text(list,content,height,fn)
        node.LayoutOrder = order
        if contrast then
            node.BackgroundColor3=Color3.new(0,0,0)
            node.TextColor3=Color3.new(1,1,1)
            node.BackgroundTransparency=0
        end
    end
    panel.BackgroundColor3 = if contrast then Color3.new(0,0,0) else Color3.fromRGB(21,45,47)
    if not state then
        row("Connecting to the harbor…",48)
        return
    end
    header.Text = (state.title or state.place).."   •   Close"
    if notice~="" then row(notice,58) end
    if not state.active then
        row("Place a Classic Campfire with two Logs. Stand near your own fire to depart.",90)
        if state.classic then
            row("Classic level "..state.classic.level.."  •  "..state.classic.logs.." Logs",48)
            row(state.classic.canCamp and "Campfire ready" or "Gather two Logs for a Campfire",52)
        end
        row("Embark",48,function() send("Classic/fire","embark") end)
    elseif state.sailing then
        row("Sailing to "..state.place,60)
    else
        row(state.region.."  •  "..state.weather.."  •  "..state.coins.." coins",50)
        if state.hazard then
            local status=if state.hazard.active then "Active" else "Clear"
            row(state.hazard.name.."  •  "..status.."  •  "..state.hazard.radius.." studs",48)
        end
        row(state.objective,50)
        if not state.cave and not state.site then
            row("Return to Classic",48,function() send("Classic/return","return") end)
        end
        if state.choices then
            for _,choice in state.choices do
                row(choice.label,54,function() send(state.site,choice.action,choice.arg) end)
            end
        else
            row("Walk to a marker and press F or tap Inspect.",62)
        end
        row("Pack   "..(state.items~="" and state.items or "empty"),72)
        row("Tools   "..(state.tools~="" and state.tools or "none"),68)
        if state.party then row("Crew "..state.party,40) end
        if state.companion then row("Companion   "..state.companion,40) end
        local names = {}
        for _,entry in state.chart do
            local prefix = if entry.done then "✓ " elseif entry.visited then "• " else "→ "
            table.insert(names,prefix..entry.name)
        end
        row(table.concat(names,"   "),math.max(56,#names*18))
    end
    row("Larger text  •  "..(large and "On" or "Off"),45,function() large=not large;render() end)
    row("High contrast  •  "..(contrast and "On" or "Off"),45,function() contrast=not contrast;render() end)
    row("Low detail  •  "..(calm and "On" or "Off"),45,function()
        calm=not calm
        Display.apply(workspace:FindFirstChild("Tidewatch"),calm)
        render()
    end)
end

local function toggle()
    panel.Visible=not panel.Visible
    signal.Visible=not panel.Visible
    if panel.Visible then render() end
end
header.Activated:Connect(function() signal.Visible=true end)
signal.Activated:Connect(toggle)
Input.InputBegan:Connect(function(key,consumed)
    if not consumed and key.KeyCode==Enum.KeyCode.J then toggle() end
end)
Remote.OnClientEvent:Connect(function(snapshot,receipt)
    state = snapshot
    if receipt then
        pending = nil
        notice = receipt.code:gsub("_"," ")
        if receipt.detail then notice ..= "  •  "..tostring(receipt.detail) end
        if receipt.code=="ARRIVED" then SoundCue.arrive() end
    end
    if state.site then panel.Visible=true;signal.Visible=false end
    signal.Text = state.active and state.place.."  •  Journal" or "Tidewatch  •  Journal"
    if panel.Visible then render() end
end)
Remote:FireServer("sync")
