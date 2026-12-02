---
title: "PB6641 addendum: the non-observation reddened three train gates and an operator gate on 2026-12-01; each costs a train round"
parent: PB6641
filed: 2026-12-01
---

# PB6641 recurs on every busy-host gate (operator, 2026-12-01 18:20)

`AnalyzerBuildsOnceDriftTests.OneReleaseBuild_BuildsTheAnalyzerOnce_AndASecondNotAtAll` was a HARNESS NON-OBSERVATION
(a Release build killed at 360 s twice, with 9-11 s of processor time, on a host 95-100 % busy) in each of these gates:

| Gate | Log | Other reds |
|---|---|---|
| train 20261201T122519Z (PB6331) | `E:\COBOL-coord\logs\train-lane-20261201T122519Z-gate1.log` | two real drift reds (the member's own) |
| train 20261201T184213Z (PB6385) | `E:\COBOL-coord\logs\train-lane-20261201T184213Z-gate1.log` | PB6640 only |
| train 20261202T012521Z (PB6385 finish, w20262256b) | `E:\COBOL-coord\logs\train-lane-20261202T012521Z-gate1.log` | none: this case alone reddened the train |
| operator gate of PB6587 (run 000001-20261201T213112Z) | `E:\COBOL-coord\scratch\w20262254a\gate-op.log` | PB6640 |

So a one-member train whose only red is this case is named red (kb/Work PB6643). The branch then goes to SPLIT, an operator
reclassifies it, and it waits for the next train. On 2026-12-01 this cost two full train rounds of about 45 minutes each
(184213Z and 012521Z). The severity MINOR understates this: until the root is fixed, every gate on a saturated host is a
coin toss on this case.

Owed is the root fix this note's body names, not a longer timeout: a Release build that survives its kill with 10 s of CPU
in 360 s is waiting on something (a build-server node, a lock), not working slowly.
