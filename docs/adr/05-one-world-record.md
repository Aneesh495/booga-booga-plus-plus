# One world record

## Context

A trade moves items across player and port records. A partial write could create goods or destroy coins.

## Decision

Commit the entire bounded shard through one update callback. Keep lease and epoch checks inside the persistence layer.

## Consequences and checks

Each shard admits 16 identities. Whole-record copies cost more as it grows. The tests inject before-write, after-write and callback retry failures.

[Implementation](../../src/server/Storage.lua) · [Diagram source](../diagrams/05-one-world-record.dot)

![One world record](../diagrams/05-one-world-record.svg)
