local Chart=require("../src/shared/Chart")
local Recipes=require("../src/shared/Recipes")
local Catalog=require("../src/server/Catalog")
local materials=Catalog.validate()
assert(materials.Beacon and materials.Timber and materials.Quartz)
local old=Chart.caves.Saltglass.gear
Chart.caves.Saltglass.gear="Unknown"
assert(not pcall(Catalog.validate))
Chart.caves.Saltglass.gear=old
Recipes.Sail.cost.Missing=1
assert(not pcall(Catalog.validate))
Recipes.Sail.cost.Missing=nil
local route=Chart.routes["Tidewatch/Saltglass"]
Chart.routes["Tidewatch/Saltglass"]=nil
assert(not pcall(Catalog.validate))
Chart.routes["Tidewatch/Saltglass"]=route
assert(Catalog.validate().Wire)
print("Content and invalid configuration checks passed")
