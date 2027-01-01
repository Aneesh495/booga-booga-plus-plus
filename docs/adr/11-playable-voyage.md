# Playable voyage

## Context

A quest completion counter alone cannot show whether tools, rare deposits and routes were actually used.

## Decision

Drive the same expedition module through a 144-step scenario. Rebuild the changing inventory and route independently in Python.

## Consequences and checks

The trace uses a synthetic clock and distance. Require six semantic changes to fail after recomputing the ordinary hash.

[Implementation](../../tools/oracle.py) · [Diagram source](../diagrams/11-playable-voyage.dot)

![Playable voyage](../diagrams/11-playable-voyage.svg)
