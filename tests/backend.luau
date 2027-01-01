local Backend=require("../src/server/Backend")
local Memory=require("../src/server/Memory")
local data,leases=Memory.new(),Memory.new()
local calls=0
local mock={PlaceId=0,GameId=0}
function mock:GetService(name)
    if name=="RunService" then return {IsStudio=function() return true end} end
    calls+=1
    if name=="DataStoreService" then return {GetDataStore=function() return data end} end
    if name=="MemoryStoreService" then return {GetHashMap=function() return leases end} end
end
local a,b=Backend.open(Backend.localOptions(),mock)
assert(a~=b and calls==0)
local private={version=1,mode="private-test",place=1,universe=2,shard="test"}
assert(not pcall(Backend.open,private,mock) and calls==0)
mock.PlaceId=1
assert(not pcall(Backend.open,private,mock) and calls==0)
mock.GameId=2
assert(not pcall(Backend.open,Backend.localOptions(),mock))
local x,y=Backend.open(private,mock)
assert(x==data and y==leases and calls==2)
private.version=2
assert(not pcall(Backend.open,private,mock) and calls==2)
print("Store configuration passed")
