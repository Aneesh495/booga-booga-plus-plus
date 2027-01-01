# Classic audit

The [creator’s page](https://spencerkesner.itch.io/soybeen) and [devlog](https://spencerkesner.itch.io/soybeen/devlog/1761131/booga-classic-booga-dig) identify upload 20349259, BOOGA BOOGA - Classic.rbxl. SHA-256 `ec5c79c5ea17ec6ab137fe2089f8fd5cbc6c3dddb2f628e33cff69d2193294c5`, 3,300,871 bytes. The other upload is BOOGA DIG.

Studio 0.751.0.7511608 opened the original as place 0. The command bar reported 17 spawn markers, 1,108 resource models, 238 critters, streaming off, gravity 196.2, automatic character loading off, respawn delay 5 s and HTTP on. The original F5 run failed before spawn. The server tried to open DataStores in an unpublished place. Legacy chat also failed. Studio reported sound permission failures.

## Parity scenarios

1. Inspect the serializer 4 profile. Expect two Logs, one Rock in slot one, Torch on arms, level one and food and water at 100.
2. Press Play. The server handles SpawnFirst and chooses a SpawnPart. The lobby character is anchored. The field character should move and lose 0.1 food per second.
3. Use the Rock on a resource, collect drops, craft a Wood Axe and place a Campfire beyond the spawn exclusion zone. The Campfire and Raft each cost two Logs.
4. Compare the toolbar and inventory before and after. Check that a duplicate request cannot deduct twice. Verify the bridge and travel back.

The first two paragraphs record observations. The scenarios above are test targets drawn from the place’s scripts. The original run stopped before scenario 1.

## Rights

Soybeen made Classic uncopylocked and flagged restricted art and audio. The original name identifies the dependency. Permission for a public Roblox derivative, branding and redistribution of upstream scripts, meshes, textures, terrain and sound is unresolved. The [Roblox copying guidance](https://en.help.roblox.com/hc/en-us/articles/203313900-How-to-Copy-an-Experience) covers the separate publication decision. The local assembler clears original sound IDs, disables HTTP and excludes the legacy chat, moderation, mail and shutdown scripts. Keep the local place private.

## Rechecking local assembly

Run `python3 tools/local_audit.py ../Classic.rbxl build/release/BoogaExpansion.rbxmx ../Tidewatch.rbxl` on an untouched output. The audit reconstructs the exact bytes from the pinned original and overlay. It checks original object paths, all new scripts, HTTP off, three unchanged terrain chunks and cleared sound references. This baseline contains 487 Sound objects and 485 nonempty sound IDs. The original edits made by Studio change the hash. Keep an unmodified local input for future builds.
