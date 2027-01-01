local Classic = {}

function Classic.count(data, name)
    local total = 0
    for _, slot in data.inventory do
        if slot.name == name then
            total += slot.quantity or 1
        end
    end
    return total
end

function Classic.canCraft(data, items, name)
    local item = items[name]
    if not item or not item.recipe or data.level < (item.craftLevel or 0) then
        return false
    end
    for ingredient, amount in item.recipe do
        if Classic.count(data, ingredient) < amount then
            return false
        end
    end
    return true
end

return Classic
