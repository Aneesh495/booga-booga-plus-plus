# Operator notes

## Safe setup

Use Python 3.14 with the standard compression.zstd module, GNU Make, curl and Git. The tools are pinned to macOS arm64 and Linux x86-64. Run `make bootstrap test`. Use a clean checkout for `make acceptance verify`. Keep the original place outside the repository. Verify the local file against [the audit](classic.md) before assembly.

## Wire and save formats

The remote `TideActions` accepts a sync string or a table with a positive integer seq, a site such as Tidewatch/bench, an action such as craft and an optional arg such as Sail. The server reads the identity from the sender. The client does not supply a location, price, reward or item count. A receipt contains the code, revision, sequence, request key and optional detail. Business rejections consume a sequence. Transport failures require a retry with the original request. A conflict requires a fresh sync.

Serializer 4 Classic data is copied into a layout 1 envelope and restored in slot order. The expansion profile has layout 2 and a bounded receipt log. State includes visited islands, tools, discovery flags, cargo, port units and linked crew records. Profiles with incompatible versions or invalid links fail during attach. Storage uses a 45-second lease, a persistent epoch and a single update callback for each action. The local adapter resets on a new Studio server.

## Recovery

- `BASELINE_HASH` means the original changed. Re-download the creator file. A Studio resave has different bytes.
- `NO_FIRE` means the server could not find a live owned Campfire in range. Check `BB_FIRE_CHECK` and `BB_REJECT` in server Output. Compare the server’s character location with the client.
- `WRITE_UNCERTAIN` means the caller cannot know if a write was committed. Retry the exact sequence. The bounded log prevents a second charge.
- `FENCED` or `LEASE_EXPIRED` requires reacquiring the shard and reloading its current state.
- `DIRTY_SOURCE` requires a clean checkout for source-bound evidence. The replay compares every intermediate balance to the independent Python model.

## Performance

Measure a fresh server, a second player and a busy market separately. Use Studio’s MicroProfiler for server heartbeat, physics and render times. Record client memory, instance count, platform and settings before and after low detail mode. The Studio session at 40cf16f reported 22,260 edit instances and 20,212 client instances at startup. Those counts are from the entire place. Frame-time and memory comparisons are pending.

## Reproduce the local probe

Build an additional disposable place with `python3 tools/assemble.py ../Classic.rbxl ../Probe.rbxl --probe`. The client probe runs once in Studio Test mode. Check BB_PROBE_RECEIPT and BB_PROBE_RETURN in Output. A new randomly selected spawn can change the walking path. Keep the failure if the probe times out. The normal place excludes the probe.

## Private play

Studio F5 uses two simulations in one process. For a separate multiplayer trial select Server & Clients with two clients. Check possession near another player’s Campfire, concurrent harvest, repeated trade, disconnect, rejoin and crew transfer. Capture only the project’s output markers. A cloud test needs a separately authorized private universe and a reviewed adapter. The shipped assembler pins local place zero. The private store factory is exercised against mocks.
