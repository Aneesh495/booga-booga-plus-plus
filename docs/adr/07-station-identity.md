# Station identity

## Context

Generated model instance names can repeat. The server needs a durable way to identify ore and check reach.

## Decision

Key stations by island and role. Derive their physical positions from the chart. Resolve the real character and anchor before applying a command.

## Consequences and checks

A marker can move visually without changing the save key. A renamed island needs a migration. The expedition checks action and depth.

[Implementation](../../src/shared/Sites.lua) · [Diagram source](../diagrams/07-station-identity.dot)

![Station identity](../diagrams/07-station-identity.svg)
