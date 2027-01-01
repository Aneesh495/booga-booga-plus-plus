local player = game:GetService("Players").LocalPlayer
local gui = player:WaitForChild("PlayerGui")
local journal = Instance.new("ScreenGui")
journal.Name = "TideJournal"
journal.ResetOnSpawn = false
journal.DisplayOrder = 10
journal.Parent = gui

local signal = Instance.new("TextLabel")
signal.Size = UDim2.fromOffset(224, 42)
signal.Position = UDim2.new(1, -236, 0, 60)
signal.BackgroundColor3 = Color3.fromRGB(23, 52, 55)
signal.TextColor3 = Color3.fromRGB(253, 224, 158)
signal.Font = Enum.Font.GothamBold
signal.TextSize = 16
signal.Text = "Tidewatch  •  Keep two logs"
signal.Parent = journal
Instance.new("UICorner", signal).CornerRadius = UDim.new(0, 8)
