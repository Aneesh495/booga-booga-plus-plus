local Chart = require(if script then game.ReplicatedStorage.Chart else "../shared/Chart")
local Inventory = require(if script then script.Parent.Inventory else "./Inventory")
local Keeper = {}
local tasks = {
    salt = {cost={Kelp=2, Wire=1}, reward=5, gift={Salt=2}, hint="Light the reef lamps."},
    pitch = {cost={Resin=2, Timber=2}, reward=5, gift={Pitch=2}, hint="Seal the hull."},
    warmth = {tool="Coat", reward=6, hint="Line a coat with fur and reed."},
    brace = {tool="Brace", reward=6, gift={Chain=1}, hint="Fit a bronze brace."},
    well = {visit="deep", cost={Chime=1}, gift={Bell=1}, reward=7, hint="Recover the chime."},
    salve = {cost={Salve=1}, gift={Tonic=2}, reward=7, hint="Treat the fever."},
    forge = {cost={Steel=1}, gift={Steel=2}, reward=8, hint="Smelt iron with ash."},
    lens = {tool="Lens", reward=8, hint="Fit a quartz lens."},
    spire = {cost={Thread=1}, gift={Thread=2}, reward=9, hint="Spin silver and flax."},
    anchor = {tool="Anchor", reward=9, hint="Join steel and chain."},
    light = {tool="Lens", cost={Bell=1,Ingot=1}, gift={Beacon=1}, reward=15, hint="Light the beacon."},
    weave = {tool = "Sail", reward = 4, hint = "Make a Sail at the workshop."},
}

function Keeper.task(id)
    return tasks[Chart.islands[id].rite]
end

function Keeper.talk(player)
    local id = player.island
    if player.quests[id] == "done" then return "COMPLETED" end
    player.quests[id] = "active"
    return "OK", Chart.islands[id].story
end

function Keeper.deliver(player)
    local id = player.island
    local task = Keeper.task(id)
    if player.quests[id] ~= "active" then return "TALK_FIRST" end
    if task.tool and not player.tools[task.tool] then return "NEED " .. task.tool end
    if task.visit and not player.discoveries[id .. "/" .. task.visit] then return "EXPLORE_FIRST" end
    if task == tasks.light then
        for _, prior in Chart.order do
            if prior ~= id and player.quests[prior] ~= "done" then return "MISSING_KEEPER" end
        end
    end
    local code = Inventory.exchange(player.bag, task.cost or {}, task.gift or {})
    if code ~= "OK" then return code end
    player.coins += task.reward
    player.quests[id] = "done"
    return "OK", task.hint
end

return Keeper
