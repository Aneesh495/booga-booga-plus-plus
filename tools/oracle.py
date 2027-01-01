"""Independent replay of the authored voyage. No Luau model imports."""
from collections import Counter

ROUTE = [
    ("Tidewatch","Reed","Copper","Sail",4),
    ("Saltglass","Kelp","Tin","Wire",5),
    ("Spindle","Resin","Copper","Pitch",5),
    ("Coldstep","Fur","Tin","Coat",6),
    ("Shalehook","Flax","Iron","Brace",6),
    ("Rimewell","Fur","Silver","Bell",7),
    ("Gloomfen","Bark","Iron","Tonic",7),
    ("Kiln","Ash","Iron","Steel",8),
    ("Suncairn","Spice","Copper","Lens",8),
    ("Needle","Flax","Silver","Thread",9),
    ("Undertow","Kelp","Tin","Anchor",9),
    ("Far Lantern","Ash","Gold","Beacon",15),
]
CAVES = {
    "Saltglass": ("dive","Reed float","Pearl"),
    "Spindle": ("cut","Shears","Amber"),
    "Rimewell": ("bridge","Brace","Chime"),
    "Kiln": ("vent","Coat","Obsidian"),
    "Suncairn": ("shade","Veil","Quartz"),
    "Undertow": ("tether","Anchor","Coral"),
}
TOOLS = {
    "Sail":{"Reed":2,"Timber":1}, "Pick":{"Timber":1,"Copper":2},
    "Shelter":{"Timber":3,"Reed":1}, "Reed float":{"Reed":1,"Kelp":1},
    "Shears":{"Wire":1,"Timber":1}, "Coat":{"Fur":2,"Reed":1},
    "Cutter":{"Timber":2,"Pitch":1,"Wire":1}, "Brace":{"Bronze":1,"Flax":1},
    "Veil":{"Spice":1,"Fur":1}, "Lens":{"Quartz":1,"Wire":1},
    "Dhow":{"Timber":3,"Pitch":1,"Steel":1}, "Anchor":{"Chain":1,"Steel":1},
}
PRODUCTS = {
    "Wire":({"Copper":1},2), "Bronze":({"Copper":1,"Tin":1},2),
    "Steel":({"Iron":2,"Ash":1},2), "Salve":({"Bark":1,"Resin":1},2),
    "Ingot":({"Gold":2,"Obsidian":1},1), "Thread":({"Silver":1,"Flax":1},2),
}
HAND_INS = {
    "Tidewatch":({"Sail":1},{}), "Saltglass":({"Kelp":2,"Wire":1},{"Salt":2}),
    "Spindle":({"Resin":2,"Timber":2},{"Pitch":2}), "Coldstep":({"Coat":1},{}),
    "Shalehook":({"Brace":1},{"Chain":1}), "Rimewell":({"Chime":1},{"Bell":1}),
    "Gloomfen":({"Salve":1},{"Tonic":2}), "Kiln":({"Steel":1},{"Steel":2}),
    "Suncairn":({"Lens":1},{}), "Needle":({"Thread":1},{"Thread":2}),
    "Undertow":({"Anchor":1},{}), "Far Lantern":({"Lens":1,"Bell":1,"Ingot":1},{"Beacon":1}),
}


def require(ok, error):
    if not ok:
        raise ValueError(error)


def replay(trace):
    require(trace.get("schema")==1 and trace.get("seed")==71217 and trace.get("mode")=="lune", "MODE")
    steps = trace["steps"]
    require(len(steps)==144, "STEP_COUNT")
    bag, tools = Counter(), set()
    index = coins = last_time = 0
    ready, complete = set(), set()
    cleared, mined = set(), set()
    renewal = {}
    cave = None
    meals = 0
    camp = pet = rest = False
    for seq, step in enumerate(steps,1):
        q = step["request"]
        action, arg, site = q["action"], q.get("arg"), q["site"]
        island, forage, ore, cargo, reward = ROUTE[index]
        now = step["time"]
        require(type(now) is int and now>=last_time, "CLOCK")
        last_time = now
        require(step["revision"]==seq+1 and q["seq"]==seq and step["code"]=="OK", "RECEIPT")
        if seq==1:
            require(action=="embark" and site=="Classic/fire", "START")
            key = "fire"
        else:
            source, key = site.split("/")
            require(source==island, "ISLAND")
        if cave:
            require(key==cave, "CAVE_POSITION")
        else:
            require(key not in ("hazard","exit","deep"), "SURFACE")
        if action in ("gather","mine"):
            require(now>=renewal.get(site,0),"RENEWAL")
            if action=="gather":
                require(key in ("shore","grove"),"GATHER_SITE")
                if key=="shore":
                    bag["Timber"]+=2
                    renewal[site]=now+8
                else:
                    bag[forage]+=3+int(pet and island=="Tidewatch")
                    renewal[site]=now+13
            elif key=="vein":
                require(ore=="Copper" or "Pick" in tools,"PICK")
                bag[ore]+=2
                renewal[site]=now+24
            else:
                require(cave=="deep" and island in cleared,"DEEP")
                bag[CAVES[island][2]]+=1
                mined.add(island)
                renewal[site]=now+55
        elif action=="craft":
            require(key=="bench" and arg in TOOLS and arg not in tools,"TOOL")
            bag.subtract(TOOLS[arg])
            tools.add(arg)
        elif action=="process":
            require(key=="bench" and arg in PRODUCTS,"PROCESS")
            require(arg!="Steel" or "Pick" in tools,"SMELT")
            cost, count = PRODUCTS[arg]
            bag.subtract(cost)
            bag[arg]+=count
        elif action=="talk":
            require(key=="keeper" and island not in complete,"KEEPER")
            ready.add(island)
        elif action=="deliver":
            require(key=="keeper" and island in ready and island not in complete,"DELIVERY")
            cost, gift = HAND_INS[island]
            for item, amount in cost.items():
                if item in TOOLS:
                    require(item in tools,"QUEST_TOOL")
                else:
                    bag[item]-=amount
            bag.update(gift)
            coins+=reward
            complete.add(island)
        elif action=="sail":
            require(key=="dock" and island in complete,"PORT")
            require(cargo in tools or bag[cargo]>0,"CARGO")
            require(index<3 or ("Dhow" if index>=8 else "Cutter") in tools,"VESSEL")
            index=(index+1)%len(ROUTE)
            require(arg==ROUTE[index][0],"ROUTE")
        elif action=="enter":
            require(key=="mouth" and island in CAVES and not cave,"MOUTH")
            cave="exit"
        elif action=="clear":
            method, gear, _ = CAVES[island]
            require(cave=="hazard" and arg==method and gear in tools and island not in cleared,"HAZARD")
            cleared.add(island)
        elif action=="rope":
            require((cave,arg) in {("exit","hazard"),("hazard","deep"),("deep","hazard"),("hazard","exit")},"ROPE")
            require(arg!="deep" or island in cleared,"PASS")
            cave=arg
        elif action=="leave":
            require(cave=="exit","EXIT")
            cave=None
        elif action=="camp":
            require(key=="camp" and "Shelter" in tools and not camp,"CAMP")
            bag["Timber"]-=1
            camp=True
        elif action=="rest":
            require(key=="camp" and camp and not rest,"REST")
            bag["Timber"]-=1
            rest=True
        elif action=="feed":
            require(key=="wild" and not pet,"FEED")
            bag[forage]-=1
            meals+=1
        elif action=="tame":
            require(key=="wild" and meals==2 and not pet,"TAME")
            pet=True
        elif action=="return":
            require(seq==len(steps) and key=="dock" and index==0,"RETURN")
        else:
            require(seq==1 and action=="embark","ACTION")
        require(all(n>=0 for n in bag.values()) and sum(bag.values())<=120,"BALANCE")
        require(step["location"]==ROUTE[index][0] and step["depth"] is bool(cave),"LOCATION")
        require(step["bag"]==dict(+bag) and step["tools"]==dict.fromkeys(tools,True),"INVENTORY")
        require(step["coins"]==coins,"COINS")
    require(len(complete)==12 and mined==cleared==set(CAVES) and bag["Beacon"]==1,"FINISH")
    require(pet and rest and action=="return","MILESTONES")
    return {"actions":len(steps),"islands":len(complete),"caves":len(mined),"coins":coins,"beacons":bag["Beacon"]}
