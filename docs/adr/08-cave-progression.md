# Cave progression

## Context

Walking alone can leave a player stuck at a cave entrance. A route across the barrier must also protect the deposit.

## Decision

Keep entry, hazard and deep stations. Use a short guide rope between adjacent stations. Require the island’s method and gear before the deep crossing.

## Consequences and checks

The deep deposit checks clearance even if the avatar walks past the barrier. The initial failed walk and later successful rope route are recorded.

[Implementation](../../src/server/Caves.lua) · [Diagram source](../diagrams/08-cave-progression.dot)

![Cave progression](../diagrams/08-cave-progression.svg)
