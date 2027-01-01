# Profile layout

## Context

Classic slots hold stack counts or a tool and its swing timer. Flattening all slots to quantities would lose toolbar order and metadata.

## Decision

Copy the serializer 4 table into a versioned envelope. Keep expansion state on a separate world record. Validate before restoring.

## Consequences and checks

The exact Classic round trip covers the creator default. Earlier serializers and live save exports require new fixtures.

[Implementation](../../src/server/Migration.lua) · [Diagram source](../diagrams/02-profile-layout.dot)

![Profile layout](../diagrams/02-profile-layout.svg)
