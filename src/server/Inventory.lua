local Inventory = {}
local capacity = 120

function Inventory.weight(bag)
    local weight = 0
    for _, count in bag do
        weight += count
    end
    return weight
end

function Inventory.exchange(bag, inputs, outputs)
    local weight = Inventory.weight(bag)
    for name, count in inputs do
        if (bag[name] or 0) < count then
            return "NEED " .. name
        end
        weight -= count
    end
    for _, count in outputs do
        weight += count
    end
    if weight > capacity then return "BAG_FULL" end
    for name, count in inputs do
        local value = bag[name] - count
        bag[name] = if value == 0 then nil else value
    end
    for name, count in outputs do
        bag[name] = (bag[name] or 0) + count
    end
    return "OK"
end

function Inventory.has(bag, cost)
    for name, count in cost do
        if (bag[name] or 0) < count then return false end
    end
    return true
end

return Inventory
