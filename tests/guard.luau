local Guard=require("../src/server/ClassicGuard")
local items={Axe={recipe={Log=1}},Log={itemType="object"},Campfire={recipe={Log=2},deployable=true}}
assert(Guard.validate("CraftItem",items,"Axe"))
assert(not Guard.validate("CraftItem",items,"Campfire"))
assert(not Guard.validate("SubmitTrade",items,"Log",1,0/0,"buy"))
assert(Guard.validate("SubmitTrade",items,"Log",2,3,"buy"))
assert(not Guard.validate("SubmitTrade",items,"Log",101,4,"sell"))
local player={}
local calls=0
local function callback(p)
    assert(p==player)
    calls+=1
end
assert(Guard.once(player,"classic-000123",callback)=="HANDLED")
assert(Guard.once(player,"classic-000123",callback)=="DUPLICATE")
assert(calls==1)
print("Classic guard passed")
