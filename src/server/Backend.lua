local Memory = require(if script then script.Parent.Memory else "./Memory")
local Backend = {}

function Backend.localOptions()
    return {version=1, mode="memory", shard="solo"}
end

function Backend.open(options, runtime)
    assert(type(options)=="table" and options.version==1,"CONFIG_VERSION")
    assert(type(options.shard)=="string" and #options.shard<=32
        and options.shard:match("^[%w_-]+$"),"SHARD")
    assert(runtime:GetService("RunService"):IsStudio(),"STUDIO_ONLY")
    if options.mode=="memory" then
        assert(runtime.PlaceId==0,"LOCAL_PLACE_ONLY")
        return Memory.new(),Memory.new()
    end
    assert(options.mode=="private-test" and type(options.place)=="number"
        and options.place>0 and options.place==runtime.PlaceId,"PRIVATE_PLACE")
    assert(options.universe==runtime.GameId and runtime.GameId>0,"PRIVATE_UNIVERSE")
    local data = runtime:GetService("DataStoreService"):GetDataStore("TidewatchPrivateV1")
    local leases = runtime:GetService("MemoryStoreService"):GetHashMap("TidewatchPrivateV1")
    return data,leases
end

return Backend
