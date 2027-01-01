local Migration = require(if script then script.Parent.Migration else "./Migration")
local Memory = {}
Memory.__index = Memory

function Memory.new()
    return setmetatable({records={}, fault=nil},Memory)
end

function Memory:UpdateAsync(key, transform, expiration)
    local fault = self.fault
    self.fault = nil
    if fault == "before" then error("BEFORE_WRITE") end
    local previous = self.records[key]
    if fault == "retry" then transform(Migration.copy(previous)) end
    local nextValue = transform(Migration.copy(previous))
    if nextValue == nil then return nil end
    self.records[key] = Migration.copy(nextValue)
    if fault == "after" then error("AFTER_WRITE") end
    return Migration.copy(nextValue)
end

return Memory
