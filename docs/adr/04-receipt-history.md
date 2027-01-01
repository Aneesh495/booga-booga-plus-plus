# Receipt history

## Context

A client can retry a request after the acknowledgement is lost. Re-running a purchase can debit twice.

## Decision

Bind a sequence to a site, action and argument. Carry the last 24 receipts with each profile, including failed business actions.

## Consequences and checks

A replay returns the same outcome. A changed operation at a used sequence conflicts. An older request expires without mutating the bag.

[Implementation](../../src/server/Transactions.lua) · [Diagram source](../diagrams/04-receipt-history.dot)

![Receipt history](../diagrams/04-receipt-history.svg)
