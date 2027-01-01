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

Chart.add("Saltglass", "Reed Coast", 235, 30, "reef", "salt", "Tin",
    "Pia", "Shellback", "The reef lamps are out. Bring me kelp and copper wire.")
Chart.add("Spindle", "Reed Coast", 465, -35, "forest", "pitch", "Copper",
    "Noll", "Pine fox", "A cracked hull needs resin. Seal it before the monsoon.")
table.insert(Chart.order, "Saltglass")
table.insert(Chart.order, "Spindle")
Chart.link("Tidewatch","Saltglass","Skiff","Sail","Reed channel",5)
Chart.link("Saltglass","Spindle","Skiff","Wire","Glass reef",7)

Chart.add("Coldstep","North Run",710,65,"tundra","warmth","Tin",
    "Mara","Snow goat","Wind has stripped the wool from our tents. Bring a lined coat.")
Chart.add("Shalehook","North Run",885,250,"highland","brace","Iron",
    "Tor","Cliff ram","The tram has lost its braces. Cast bronze and bring flax.")
Chart.add("Rimewell","North Run",750,470,"tundra","well","Silver",
    "Edda","Ice fox","The ice well has gone quiet. Find the bell under the frozen lip.")
Chart.add("Gloomfen","North Run",500,445,"mangrove","salve","Iron",
    "Jory","Mud newt","Bark will draw the poison out. Boil it with resin and bring me a salve.")
for _, id in {"Coldstep","Shalehook","Rimewell","Gloomfen"} do table.insert(Chart.order,id) end
Chart.link("Spindle","Coldstep","Skiff","Pitch","Broken shoals",8)
Chart.link("Coldstep","Shalehook","Cutter","Coat","Whitewater",9)
Chart.link("Shalehook","Rimewell","Cutter","Brace","Scree drop",7)
Chart.link("Rimewell","Gloomfen","Cutter","Bell","Fog bank",9)

Chart.add("Kiln","Ash Sea",285,560,"volcanic","forge","Iron",
    "Bren","Cinder boar","The forge needs clean iron. Wash the ash out before firing it.")
Chart.add("Suncairn","Ash Sea",50,495,"desert","lens","Copper",
    "Sol","Sand skink","The sun compass broke. Grind a quartz lens to find the path home.")
Chart.add("Needle","Ash Sea",-175,385,"highland","spire","Silver",
    "Ari","Kite","The kite line has torn. We need silver thread for the new line.")
Chart.add("Undertow","Outer Sea",-215,125,"reef","anchor","Tin",
    "Nia","Tide crab","The tide gate slips every evening. Bring a new anchor.")
Chart.add("Far Lantern","Outer Sea",-205,-125,"volcanic","light","Gold",
    "Ren","Ember tern","Bring a lens, a bell and a sun ingot to light the last beacon.")
for _, id in {"Kiln","Suncairn","Needle","Undertow","Far Lantern"} do table.insert(Chart.order,id) end
Chart.link("Gloomfen","Kiln","Cutter","Tonic","Blackwater",8)
Chart.link("Kiln","Suncairn","Cutter","Steel","Caldera mouth",9)
Chart.link("Suncairn","Needle","Dhow","Lens","Sun path",10)
Chart.link("Needle","Undertow","Dhow","Thread","Crosswind",8)
Chart.link("Undertow","Far Lantern","Dhow","Anchor","Last current",11)
Chart.link("Far Lantern","Tidewatch","Dhow","Beacon","Homeward tide",8)

Chart.cave("Saltglass","Flood Arch","Surge","Reed float","Pearl","dive")
Chart.cave("Spindle","Root Vault","Thorns","Shears","Amber","cut")
Chart.cave("Rimewell","Bell Hollow","Thin ice","Brace","Chime","bridge")
Chart.cave("Kiln","Red Fissure","Fumes","Coat","Obsidian","vent")
Chart.cave("Suncairn","Mirror Well","Glare","Veil","Quartz","shade")
Chart.cave("Undertow","Siphon","Updraft","Anchor","Coral","tether")

return Chart
