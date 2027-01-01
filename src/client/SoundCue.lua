local SoundCue = {}
local function load()
    local id = script.Parent:WaitForChild("Journal"):GetAttribute("DockSound")
    if type(id) ~= "string" or not id:match("^%d+$") then return nil end
    local sound = Instance.new("Sound")
    sound.SoundId = "rbxassetid://" .. id
    sound.Volume = .65
    sound.Parent = game:GetService("SoundService")
    return sound
end

local dock = load()
function SoundCue.arrive()
    if dock then dock:Play() end
end

return SoundCue
