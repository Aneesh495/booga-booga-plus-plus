local Recipes = {
    Sail = {cost = {Reed=2, Timber=1}, tool = true},
    Pick = {cost = {Copper=2, Timber=1}, tool = true},
    Shelter = {cost = {Timber=3, Reed=1}, tool = true},
    Stew = {cost = {Reed=1, Kelp=1}, output = {Stew=2}},
    Wire = {cost = {Copper=1}, output = {Wire=2}},
    Bronze = {cost = {Copper=1, Tin=1}, output = {Bronze=2}},
}
return Recipes
