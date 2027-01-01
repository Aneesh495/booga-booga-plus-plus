local Chart = require(if script then script.Parent.Chart else "./Chart")
local Sites = {}

local function add(list, island, key, title, x, z, cave, actions)
    local id = island .. "/" .. key
    list[id] = {id=id, island=island, key=key, title=title, x=x, z=z, cave=cave, actions=actions}
end

function Sites.position(site)
    local island = Chart.islands[site.island]
    local height = if site.cave then -100 else 8
    return 6000 + island.x + site.x, height, 6000 + island.z + site.z
end

function Sites.build()
    local list = {}
    for _, id in Chart.order do
        local island = Chart.islands[id]
        add(list,id,"dock","Harbor",0,-40,false,{"sail","return","party","join","leaveParty","give"})
        add(list,id,"shore","Drift line",-16,-23,false,{"gather"})
        add(list,id,"grove",island.biome .. " forage",-30,9,false,{"gather"})
        add(list,id,"vein",island.ore .. " seam",31,16,false,{"mine"})
        add(list,id,"bench","Workshop",14,-17,false,{"craft","process"})
        add(list,id,"keeper",island.keeper,1,-4,false,{"talk","deliver"})
        add(list,id,"camp","Campsite",-13,22,false,{"camp","rest"})
        add(list,id,"market","Trading post",24,-27,false,{"buy","sell","ship"})
        add(list,id,"wild",island.animal,-22,-10,false,{"feed","tame"})
        local cave = Chart.caves[id]
        if cave then
            add(list,id,"mouth",cave.name,5,36,false,{"enter"})
            add(list,id,"exit","Daylight",0,-24,true,{"leave","rope"})
            add(list,id,"deep",cave.vein,0,22,true,{"mine","rope"})
            add(list,id,"hazard",cave.hazard,0,0,true,{"clear","rope"})
        end
    end
    return list
end

return Sites
