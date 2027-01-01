local Migration = require("../src/server/Migration")
local catalog = {Log={itemType="object"}, Rock={itemType="tool"}, ["Wood Axe"]={itemType="tool"}}
local profile = {serializer=4,level=1, inventory={{name="Log",quantity=2},{name="Wood Axe",lastSwing=3}},
    toolbar={{name="Rock",lastSwing=0},{},{},{},{},{}},armor={arms="Torch"},stats={food=99.5,water=100}}
local snapshot = Migration.import(profile, catalog)
profile.inventory[1].quantity = 1
local restored = Migration.restore(snapshot, catalog)
assert(restored.inventory[1].quantity == 2 and restored.inventory[2].lastSwing == 3)
assert(restored.toolbar[1].name == "Rock" and restored.stats.food == 99.5)
restored.inventory[1].quantity = -1
assert(not pcall(Migration.import, restored, catalog))
assert(snapshot.classic.inventory[1].quantity == 2)
assert(not pcall(Migration.restore, {layout=2,classic=profile},catalog))
profile.serializer = 3
assert(not pcall(Migration.import, profile,catalog))
print("Serializer 4 migration passed")
