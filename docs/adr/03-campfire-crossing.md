# Campfire crossing

## Context

The client can request an island jump even when standing at someone else’s fire.

## Decision

Read the actual deployed structure, owner, root position and server profile. Save the Classic return transform in the player session.

## Consequences and checks

The crossing requires a live fire within 14 studs. A death clears the return transform. A rejected request consumes a new sequence.

[Implementation](../../src/server/Bridge.lua) · [Diagram source](../diagrams/03-campfire-crossing.dot)

![Campfire crossing](../diagrams/03-campfire-crossing.svg)
