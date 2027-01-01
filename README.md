# Booga Booga++

A local Roblox Studio expansion for Soybeen’s Booga Booga Classic. A Campfire opens a route to Tidewatch. Make a sail, trade at local ports and help twelve keepers light the last beacon.

**Preview.** The deterministic expedition completes all twelve islands and six caves in Lune. Studio reached Saltglass and Flood Arch on an earlier build. A separate Studio probe verified direct return to Classic and a duplicate embark. [Test results and limitations](docs/acceptance.md)

## Local test

Use Python 3.14, GNU Make, curl and Git on Apple silicon or Linux x86-64. Download BOOGA BOOGA - Classic.rbxl from the [creator’s page](https://spencerkesner.itch.io/soybeen). Keep both place files outside the checkout. The original must match the [pinned hash](docs/classic.md).

```sh
make bootstrap test
make assemble CLASSIC="../BOOGA BOOGA - Classic.rbxl" OUTPUT=../Tidewatch.rbxl
```

Open the resulting file in Roblox Studio and press F5. Wait for the lobby, select Play, gather Logs and place a Campfire. Stand near it and press J. Inspect island stations with F. The [field guide](docs/guide.md) covers the first crossing, recipe, cave and crew transfer.

## Reproduce the expedition

```sh
make demo
make acceptance verify
```

The demo drives the same Luau handlers as Studio. The acceptance run uses a synthetic clock and proximity inputs, repeats every request and restarts the mock store. The independent Python verifier recomputes each balance and checks six altered traces. Run on a clean Git checkout to bind results to a commit.

The original scripts manage spawning, hunger, crafting and placement. The local adapter uses memory profiles. The assembled place contains upstream material and is for local testing only. The release contains the overlay, source, original dock sound and evidence. [Classic audit](docs/classic.md) · [Operations](docs/operations.md) · [Architecture](docs/architecture.md)
