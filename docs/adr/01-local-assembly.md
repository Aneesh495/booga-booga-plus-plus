# Local assembly

## Context

The binary reader encounters terrain properties outside the supported Lune schema. Dropping them risks changing the terrain under Classic spawn points.

## Decision

Pin the Classic SHA-256 and splice script properties into the original binary. Preserve the three terrain chunks byte for byte.

## Consequences and checks

An upstream edit requires a fresh audit. Validate with a wrong-hash input and a second read of the assembled file.

[Implementation](../../tools/places.py) · [Diagram source](../diagrams/01-local-assembly.dot)

![Local assembly](../diagrams/01-local-assembly.svg)
