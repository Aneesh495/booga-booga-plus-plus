local Display = {}

function Display.apply(root,low)
    if not root then return end
    for _, part in root:GetDescendants() do
        if part:IsA("BasePart") and part:GetAttribute("Detail") then
            part.LocalTransparencyModifier = if low then 1 else 0
        elseif part:IsA("PointLight") then
            part.Enabled = not low
        end
    end
end

return Display
