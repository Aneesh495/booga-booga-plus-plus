local State=require("../src/server/State")
local View=require("../src/server/JournalView")
local Sites=require("../src/shared/Sites").build()
local w=State.world()
local a=State.join(w,"1")
a.bag.Timber=2
a.bag.Reed=1
local snapshot=View.snapshot(w,"1",1)
assert(snapshot.items=="1 Reed, 2 Timber" and #snapshot.chart==2)
for key,site in Sites do
    if site.island==a.island then
        local options=View.options(w,"1",site,{})
        for _,option in options do assert(table.find(site.actions,option.action)) end
        assert(#options>0,key)
    end
end
print("Journal options passed")
