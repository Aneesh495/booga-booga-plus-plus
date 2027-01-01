local State = require(if script then script.Parent.State else "./State")
local Tx = require(if script then script.Parent.Transactions else "./Transactions")
local Chart = require(if script then game.ReplicatedStorage.Chart else "../shared/Chart")
local Storage = {}
Storage.__index = Storage

function Storage.open(dataStore, leases, shard, session, clock)
    assert(type(shard) == "string" and #shard <= 32 and #session > 0, "SHARD")
    local self = setmetatable({
        store=dataStore, leases=leases, shard=shard, token=session, clock=clock,
        leaseUntil=0, fence=0,
    },Storage)
    return self
end

function Storage:renew()
    local now = self.clock()
    local ok, lease = pcall(self.leases.UpdateAsync,self.leases,self.shard,function(current)
        if current and current.owner ~= self.token and current.expires > now then return nil end
        return {owner=self.token,expires=now+45}
    end,60)
    if not ok or not lease or lease.owner ~= self.token then
        self.leaseUntil = 0
        return false
    end
    self.leaseUntil = lease.expires
    return true
end

function Storage:attach()
    if not self:renew() then return "LEASE_BUSY" end
    local ok, record = pcall(self.store.UpdateAsync,self.store,self.shard,function(current)
        local world = current or State.world()
        assert(world.version==Chart.version and world.seed==Chart.seed,"WORLD_VERSION")
        for id, profile in world.players do
            world.players[id] = State.loadPlayer(profile)
        end
        if world.owner ~= self.token then
            world.epoch += 1
            world.owner = self.token
        end
        return world
    end)
    if not ok or not record then return "OPEN_FAILED" end
    self.fence = record.epoch
    self.world = record
    return "OK"
end

function Storage:commit(transform)
    if not self.world or self.leaseUntil <= self.clock() then return nil, "LEASE_EXPIRED" end
    local result
    local ok, saved = pcall(self.store.UpdateAsync,self.store,self.shard,function(current)
        if not current or current.epoch ~= self.fence or current.owner ~= self.token
            or self.clock() >= self.leaseUntil then return nil end
        local nextWorld, receipt = transform(current)
        result = receipt
        return nextWorld
    end)
    if not ok then return nil, "WRITE_UNCERTAIN" end
    if not saved then return nil, "FENCED" end
    self.world = saved
    return result, "OK"
end

function Storage:join(id)
    return self:commit(function(world)
        local _, fresh = State.join(world,id)
        if fresh then world.revision += 1 end
        return world, {code="OK",fresh=fresh}
    end)
end

function Storage:act(id, request, execute)
    if not Tx.validate(request) then return {code="BAD_REQUEST"} end
    local receipt, reason = self:commit(function(world)
        return execute(world,id,request)
    end)
    return receipt or {code=reason,seq=request.seq}
end

return Storage
