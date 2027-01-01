local Chart = {
    version = 1,
    seed = 71217,
    order = {"Tidewatch"},
    islands = {},
    routes = {},
    caves = {},
}

-- Survey coordinates are local to the new archipelago, in studs.
function Chart.add(id, region, x, z, biome, rite, ore, keeper, animal, story)
    assert(not Chart.islands[id] and #id < 28, "ISLAND_ID")
    Chart.islands[id] = {
        id = id, x = x, z = z, region = region, biome = biome,
        rite = rite, ore = ore, keeper = keeper, animal = animal, story = story,
    }
end

Chart.add("Tidewatch", "Reed Coast", 0, 0, "marsh", "weave", "Copper",
    "Iva", "Reed hare", "A storm snapped the moorings. Weave a sail from the reeds.")

function Chart.link(from, to, vessel, cargo, passage, seconds)
    assert(Chart.islands[from] and Chart.islands[to], "ENDPOINT")
    assert(seconds > 0 and seconds <= 30, "DURATION")
    local id = from .. "/" .. to
    assert(not Chart.routes[id], "ROUTE")
    Chart.routes[id] = {from = from, to = to, vessel = vessel, cargo = cargo, passage = passage, seconds = seconds}
end

function Chart.cave(island, name, hazard, gear, vein, method)
    assert(Chart.islands[island] and not Chart.caves[island], "CAVE_ID")
    Chart.caves[island] = {name = name, hazard = hazard, gear = gear, vein = vein, method = method}
end

return Chart
