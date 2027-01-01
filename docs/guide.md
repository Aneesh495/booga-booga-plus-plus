# Walking the coast

## 1. Leave Classic

Open the local place and select Test in Studio. Wait for the lobby to finish loading. Choose Play. The Rock starts in slot one and the bag has two Logs. Use the Rock to collect extra wood. A Campfire costs two Logs. Place it on land more than 25 studs from a spawn and within 50 studs of your character. Walk close to it, press J and choose Embark. The server checks the structure owner, current character and distance before using Classic’s teleport event. [Bridge](../src/server/Bridge.lua)

## 2. Make the first sail

Press F or tap Inspect near each marker. Gather at the drift line and the grove. Talk to Iva, use the bench to turn two Reed and one Timber into a Sail, then deliver Iva’s request. Inspect the harbor and select Saltglass. The crossing uses a Skiff. Returning to a previously visited neighbor requires no new supplies. [Keeper rules](../src/server/Keeper.lua) · [Sailing](../src/server/Sailing.lua)

## 3. Explore Flood Arch

Keep a Reed from Tidewatch and gather Kelp at Saltglass. Make a Reed float. Enter Flood Arch, follow the rope, choose dive and cross to the Pearl seam. Mine, then follow the guide rope back to daylight. The deposit checks the barrier even if the avatar walks around it. On the surface the journal has a direct return action. [Caves](../src/server/Caves.lua) · [Harvest](../src/server/Harvest.lua)

## 4. Trade with a crew

One player creates a crew at the dock. A second player joins while the leader is nearby. Carry one Timber to the dock and choose the other player as the recipient. The transfer succeeds only when the receiver has capacity. Ports also buy and sell one unit at a time. Ship two local units to a charted adjacent port for one coin. The destination must have room when the shipment arrives. [Crew](../src/server/Crew.lua) · [Market](../src/server/Market.lua)

## Full route

Keep enough Timber, Reed and Copper for the Pick, Shelter and Wire. Pick up Tin at Saltglass for Bronze. Resin from Spindle earns Pitch for the Cutter. Find Fur on Coldstep, then Flax and Iron at Shalehook. Use the Brace at Bell Hollow and trade the Chime for the Bell. Bring Resin to Gloomfen to make Salve. Refine Iron with Ash at Kiln. Take Obsidian from Red Fissure. Use the Veil at Suncairn, Quartz for the Lens, and Steel for the Dhow. Spin Thread at Needle, fit an Anchor at Undertow, and use Gold and Obsidian for the last Ingot. Ren lights the beacon at Far Lantern.

The [replay driver](../tools/voyage.luau) gives the exact action order. It uses a synthetic clock, fixed proximity and a simulated fire. The Studio session covered the first two islands and Flood Arch on an earlier build.
