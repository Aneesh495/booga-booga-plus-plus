local State=require("../src/server/State")
local Wildlife=require("../src/server/Wildlife")
local Sites=require("../src/shared/Sites")
local world=State.world()
local a=State.join(world,"a")
local b=State.join(world,"b")
a.bag.Reed=3
b.bag.Reed=2
local site=Sites.build()["Tidewatch/wild"]
assert(Wildlife.feed(world,a,site,nil,0,"a")=="OK")
assert(Wildlife.feed(world,b,site,nil,3,"b")=="BUSY" and b.bag.Reed==2)
assert(Wildlife.tame(world,a,site,nil,3,"a")=="FEED_TWICE")
assert(Wildlife.feed(world,a,site,nil,4,"a")=="OK")
assert(Wildlife.tame(world,b,site,nil,4,"b")=="FEED_TWICE")
assert(Wildlife.tame(world,a,site,nil,4,"a")=="OK")
assert(Wildlife.feed(world,b,site,nil,100,"b")=="TAMED")
print("Wildlife ownership passed")
