local Migration = require(if script then script.Parent.Migration else "./Migration")
local Transactions = {}
local window = 24

local function validToken(value)
    return type(value) == "string" and #value > 0 and #value <= 64 and value:match("^[%w /._%-]+$") ~= nil
end

function Transactions.validate(request)
    if type(request) ~= "table" or getmetatable(request) then return false end
    if not validToken(request.action) or not validToken(request.site) then return false end
    if type(request.seq) ~= "number" or request.seq < 1 or request.seq > 2147483647 or request.seq % 1 ~= 0 then
        return false
    end
    if request.arg ~= nil and not validToken(request.arg) then return false end
    for key in request do
        if key ~= "seq" and key ~= "site" and key ~= "action" and key ~= "arg" then return false end
    end
    return true
end

local function fingerprint(request)
    return table.concat({request.site, request.action, request.arg or ""}, "|")
end

function Transactions.run(world, id, request, execute)
    if not Transactions.validate(request) then return world, {code = "BAD_REQUEST"} end
    local actor = world.players[id]
    if not actor then return world, {code = "UNKNOWN_PLAYER"} end
    local seq = request.seq
    local key = fingerprint(request)
    if seq <= actor.sequence then
        for _, receipt in actor.receipts do
            if receipt.seq == seq then
                if receipt.key ~= key then return world, {code = "CONFLICT", seq = seq} end
                local replay = table.clone(receipt)
                replay.replay = true
                return world, replay
            end
        end
        return world, {code = "EXPIRED", seq = seq}
    end
    if seq ~= actor.sequence + 1 then return world, {code = "GAP", seq = seq} end

    local draft = Migration.copy(world)
    local ok, code, detail = pcall(execute, draft, id, request)
    if not ok or type(code) ~= "string" then return world, {code = "RETRY", seq = seq} end
    if code ~= "OK" then
        -- A rejected action still consumes its sequence without applying partial mutations.
        draft = Migration.copy(world)
    end
    local player = draft.players[id]
    player.sequence = seq
    draft.revision += 1
    local receipt = {seq = seq, code = code, key = key, revision = draft.revision, detail = detail}
    table.insert(player.receipts, receipt)
    if #player.receipts > window then table.remove(player.receipts, 1) end
    return draft, table.clone(receipt)
end

return Transactions
