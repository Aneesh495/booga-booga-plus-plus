# Trade and freight

## Context

A fixed price lets players drain a port without a supply response. Cargo must survive an interrupted delivery.

## Decision

Quote from local units and recompute on purchase. Reserve two units before setting a shipment deadline. Leave cargo pending if the destination is full.

## Consequences and checks

A late arrival can change future quotes. The market test checks conservation, duplicate shipment and early delivery.

[Implementation](../../src/server/Market.lua) · [Diagram source](../diagrams/09-trade-and-freight.dot)

![Trade and freight](../diagrams/09-trade-and-freight.svg)
