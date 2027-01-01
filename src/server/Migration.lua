local Migration = {}

local function integer(value, min, max)
    return type(value) == "number" and value >= min and value <= max and value % 1 == 0
end

local function copy(value, depth, budget)
    if type(value) == "number" then
        assert(value == value and math.abs(value) < math.huge, "NONFINITE")
    elseif type(value) == "string" then
        assert(#value <= 16384 and utf8.len(value), "STRING")
    elseif type(value) == "table" then
        assert(depth < 12 and not getmetatable(value), "DEPTH")
        local result = {}
        for key, child in value do
            assert(type(key) == "string" or integer(key, 1, 8192), "KEY")
            budget.n -= 1
            assert(budget.n >= 0, "SIZE")
            result[key] = copy(child, depth + 1, budget)
        end
        return result
    else
        assert(type(value) == "boolean" or value == nil, "TYPE")
    end
    return value
end

function Migration.copy(value)
    return copy(value, 0, {n = 30000})
end

-- Keep ordered slots and metadata, including tools without a quantity.
function Migration.import(data, catalog)
    assert(type(data) == "table" and data.serializer == 4, "CLASSIC_VERSION")
    assert(integer(data.level, 1, 1000000), "LEVEL")
    assert(type(data.inventory) == "table" and #data.inventory <= 512, "INVENTORY")
    assert(type(data.toolbar) == "table" and #data.toolbar == 6, "TOOLBAR")
    for index, slot in data.inventory do
        assert(integer(index, 1, #data.inventory) and type(slot) == "table", "SLOT")
        local item = catalog[slot.name]
        assert(item and item.itemType, "UNKNOWN_ITEM")
        if slot.quantity == nil then
            assert(item.itemType == "tool", "MISSING_QUANTITY")
        else
            assert(integer(slot.quantity, 1, 1500), "QUANTITY")
        end
    end
    for index, slot in data.toolbar do
        assert(integer(index, 1, 6) and type(slot) == "table", "BAR_SLOT")
        if slot.name then
            assert(catalog[slot.name] and catalog[slot.name].itemType == "tool", "BAR_TOOL")
        end
    end
    return {layout = 1, classic = Migration.copy(data)}
end

function Migration.restore(snapshot, catalog)
    assert(type(snapshot) == "table" and snapshot.layout == 1, "LAYOUT")
    return Migration.import(snapshot.classic, catalog).classic
end

return Migration
