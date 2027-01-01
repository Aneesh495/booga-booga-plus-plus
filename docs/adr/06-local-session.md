# Local session

## Context

An unpublished Classic place throws on GetDataStore. A private API trial would need a specifically authorized test universe.

## Decision

Select in-memory stores for place zero. Require an exact positive place and universe pair for the private store factory.

## Consequences and checks

Opening or losing a lease can fail. A new play session starts fresh in local mode. Actual cloud reads and writes remain unverified.

[Implementation](../../src/server/Backend.lua) · [Diagram source](../diagrams/06-local-session.dot)

![Local session](../diagrams/06-local-session.svg)
