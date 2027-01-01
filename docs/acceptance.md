# Preview status

| Gate | Result |
| --- | --- |
| G01 | Classic opened in Studio. Original F5 failed on DataStore. Local adapter reached the field and placed a Campfire. Asset rights and full parity remain open. |
| G02 | Lune replay reached 12 islands, six caves and the beacon. Studio reached Tidewatch, Saltglass and Flood Arch on 40cf16f. Other regions need real play. |
| G03 | The actual starter profile round-tripped in Studio. Synthetic failures, duplicate actions and restart passed. Legacy player saves and live cloud services need verification. |
| G04 | Local solo Studio only. Two-actor tests used mocks. A later solo probe completed the direct return after a duplicate embark. |
| G05 | The public payload contains authored scripts, an original sound effect and reviewable evidence. The local assembly still depends on upstream art. |
| G06 | Preview delivery only. Production source and meaningful history thresholds remain open. |

## Evidence

[Classic session](observations.json) · [First expansion session](coast.json) · [Cave retest](recheck.json) · [Return attempt](return-attempt.json) · [Round-trip probe](probe.json)

The earlier expansion test exposed a journal startup race. The rebuilt journal opened, and the guide rope enabled passage to the Pearl seam. The subsequent walk to the dock failed. The direct return test encountered a new problem. One client measured 9.18 studs to a fire but the server did not report a successful embark. A later build adds rejection diagnostics and guards keyboard input while the Classic UI initializes.

The optional probe on 9550f5d used the normal Classic network and walked to an owned fire. The server accepted one embark, returned the receipt on replay and accepted a direct return. The client confirmed zero remaining Logs, the original Rock and a position 11 studs from the Campfire. This was a different Studio session from the cave run. The first Server and Clients launch started a local server with zero clients.

These captures are selected Studio Output records and operator observations. The replay verifier checks their recorded sequence and separately audits the current source in Lune. It cannot authenticate the Studio logs or reproduce the original run from a packaged file alone.
