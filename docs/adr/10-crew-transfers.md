# Crew transfers

## Context

Invitations alone cannot prove that a receiving player is nearby or that their pack has room.

## Decision

Require shared membership and measured proximity at the dock. Spend and credit inside one candidate world. Discard the candidate on failure.

## Consequences and checks

Leader departure dissolves the crew. A full receiver leaves the sender’s inventory intact. Only the server determines the target.

[Implementation](../../src/server/Crew.lua) · [Diagram source](../diagrams/10-crew-transfers.dot)

![Crew transfers](../diagrams/10-crew-transfers.svg)
