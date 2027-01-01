# Booga Booga++

A local Roblox Studio expansion for Soybeen’s Booga Booga Classic. Bring the original place from the [creator’s download](https://spencerkesner.itch.io/soybeen). Pick the Classic file. The overlay contains only new code.

## Local test

Install Python 3.14, Rojo 7.8.1 and Lune 0.11.2. Keep both place files outside the checkout.

```sh
lune run tests/baseline.luau
python3 tools/assemble.py ../Classic.rbxl ../Tidewatch.rbxl
```

Open the resulting file in Studio and press F5. The local adapter uses in-memory profiles. The original scripts manage spawning, hunger, crafting and placement. See [the audit](docs/classic.md) for the compatibility changes.
