local State=require("../src/server/State")
local Survival=require("../src/server/Survival")
local sites=require("../src/shared/Sites").build()
local p=State.player()
local site=sites["Tidewatch/camp"]
p.bag.Timber=2
assert(Survival.camp(nil,p,site)=="NEED Shelter")
p.tools.Shelter=true
assert(Survival.camp(nil,p,site)=="OK")
assert(Survival.rest(nil,p,site,nil,0)=="OK")
assert(Survival.rest(nil,p,site,nil,30)=="RESTING")
local observed={}
for i=0,3 do observed[Survival.weather("Tidewatch",i*90)]=true end
assert(observed.Storm and observed.Clear)
print("Weather and camp checks passed")
