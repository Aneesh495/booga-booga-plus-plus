local Classic = require("../src/shared/Classic")
local data = {level=1, inventory={{name="Log", quantity=2}}}
local items = {Campfire={craftLevel=1, recipe={Log=2}},Raft={craftLevel=1, recipe={Log=2}}}
assert(Classic.canCraft(data, items, "Campfire"))
assert(Classic.canCraft(data, items, "Raft"))
data.inventory[1].quantity = 1
assert(not Classic.canCraft(data, items, "Raft"))
assert(not Classic.canCraft(data, items, "unknown"))
print("Classic recipe checks passed")
