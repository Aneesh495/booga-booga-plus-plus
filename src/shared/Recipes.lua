local Recipes = {
    Steel = {cost={Iron=2,Ash=1}, output={Steel=2}, requires="Pick"},
    Lens = {cost={Quartz=1,Wire=1}, tool=true},
    Thread = {cost={Silver=1,Flax=1}, output={Thread=2}},
    Anchor = {cost={Chain=1,Steel=1}, tool=true},
    Dhow = {cost={Timber=3,Pitch=1,Steel=1}, vessel=true, tool=true},
    Ingot = {cost={Gold=2,Obsidian=1}, output={Ingot=1}},
    Coat = {cost={Fur=2, Reed=1}, tool=true},
    Cutter = {cost={Timber=2, Pitch=1, Wire=1}, vessel=true, tool=true},
    Brace = {cost={Bronze=1, Flax=1}, tool=true},
    Salve = {cost={Bark=1, Resin=1}, output={Salve=2}},
    Sail = {cost = {Reed=2, Timber=1}, tool = true},
    Pick = {cost = {Copper=2, Timber=1}, tool = true},
    Shelter = {cost = {Timber=3, Reed=1}, tool = true},
    Stew = {cost = {Reed=1, Kelp=1}, output = {Stew=2}},
    Wire = {cost = {Copper=1}, output = {Wire=2}},
    Bronze = {cost = {Copper=1, Tin=1}, output = {Bronze=2}},
}
return Recipes
