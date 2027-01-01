local Recipes = require(if script then game.ReplicatedStorage.Recipes else "../shared/Recipes")
local Inventory = require(if script then script.Parent.Inventory else "./Inventory")
local Workshop = {}

function Workshop.make(player, name)
    local recipe = Recipes[name]
    if not recipe then return "UNKNOWN_RECIPE" end
    if recipe.tool and player.tools[name] then return "ALREADY_OWNED" end
    if recipe.requires and not player.tools[recipe.requires] then return "NEED " .. recipe.requires end
    local code = Inventory.exchange(player.bag, recipe.cost, recipe.output or {})
    if code ~= "OK" then return code end
    if recipe.tool then player.tools[name] = true end
    if recipe.vessel then player.vessel = name end
    return "OK", name
end

return Workshop
