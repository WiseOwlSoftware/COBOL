# PB7104 — three GREEN, reviewed trains dissolved by a landing check's refusal

**Window and sources.** 2026-12-10 08:30Z to 2026-12-13 09:30Z, both lanes: the trains' records
(`<coord>/train-lane/<account>/history.jsonl` and `trains/`), the landing attempts and their logs
(`<coord>/land-lane/attempts`, `<coord>/logs/land-lane-<id>.log`), the shelved train reports
(`<coord>/scratch/reports/*.red`), each train worktree's gate runs (`TestResults/build-local/<run>/verdict.json`: the
run's start stamp to its verdict file), the merged pull requests (`gh pr list --state merged`), the enqueue units'
records and the survey.

**Where the 25 trains that ended GREEN went.** 18 merged under their own pull request (merge 74790b7feb, merge 685ff4f48a, merge cc785f09b9, merge a49722839f,
merge ce6631d155, merge 8f9c99f143, merge a5b22b471a, merge afea3e0093, merge 63bf0ee2e1, merge 56687efc3c, merge afc419288e, merge d5cfdf8a59, merge cfbcd4590e, merge 7aeea06fff, merge e0a2865985, merge 9502e970b7, merge 066dcd616b, merge c551648ada). 2 reached main
through a carrier: 20261211T083930Z (merged into `worktree-wf_d8a3f3e6-22b-1`, which landed as merge 7aeea06fff) and the operator
lane's 20261213T014516Z (merge 4320ee8aea, commit 41933d4244). 1 was in review: 20261213T083925Z. 1 was stopped on successive
conflicts: 20261213T053532Z (attempts 001663 and 001665, exit 4; its conflict finisher works on it). 3 were
dissolved. The brief that asked for this count had one carrier, which sums to 24, not 25.

**The three dissolved trains.** Each was GREEN and reviewed CLEAN, and `enqueue.py land` refused it exit 6;
`land_lane.refuse_train` shelved its released report and released every member.

| Train | Members | Its gates (minutes, verdict) | Review | Attempt | The refusal |
|---|---|---|---|---|---|
| 20261212T190414Z | 4 | 108.2 GREEN (the train's), 89.2 GREEN, 13.8 GREEN | CLEAN after 3 rounds | 001657, 00:27:42Z, `fe403a7241` to `3c04fa9754` | `coverage.py --check`: CONFORMANCE SUITE RED, 3 refusals over 11993 tests; POINTS 85 STALE |
| 20261212T220115Z | 3 | 81.2 NOT RUN (host-exhausted), 29.7 GREEN (the train's), 10.0 GREEN | CLEAN after 2 rounds | 001658, 00:57:13Z, `3629a1d0df` to `23c0bcbb1b` | `coverage.py --check`: CONFORMANCE SUITE RED, 2 refusals over 12000 tests; POINTS 85 STALE |
| 20261213T002418Z | 1 | GREEN (the train's, run 000001: its directory is gone; at most 22.7 between its start and the release), 1.6 RED, 21.3, 15.5 and 17.6 GREEN | CLEAN after 4 rounds; #2746 bounced twice | 001666, 08:10:48Z, `3d3f5f9740` to `947a022ce4` | NO ENTRY: the branch adds no single stamped DEVLOG entry to title its pull request |

Their gates ran 305.3 GREEN minutes plus the third train's own (at most 22.7), and 9 review rounds ended CLEAN; the
dissolution kept none of it. `enqueue.refusing_output` on the recorded logs returns the two coverage lines for 001657
and 001658 and nothing for 001666 (NO ENTRY refuses before any check runs).

**What became of the members.** Two of the first train's four (`worktree-wf_62226f5a-960-2`,
`worktree-wf_cec18d93-c6d-1`) rode 20261213T005509Z, built 27 minutes after the refusal and merged as merge 9502e970b7; the other
two had not been carried again when measured. The second train's three rode 20261213T013219Z, built 35 minutes after
the refusal: RED, three bisection subsets, finished red at 03:15:32Z; `worktree-wf_a12e6688-8e0-1` then rode
20261213T035157Z: RED, two subsets, finished red at 05:34:17Z, 205.5 minutes from build to finish over the two. The
third train's member had not been carried again when measured.

**What the hand did.** Three enqueue units of account 2 were chosen for "stopped landings:
train-20261212T190414Z (exit 6), train-20261212T220115Z (exit 6)", 336.2 s, 266.2 s and 279.1 s (the first logged in
`<coord>/logs/20261212-173259-enqueue.jsonl`). None dispatched a finisher; the third collected both attempts ("The lane
shelved both trains and put their member branches back to READY"). The survey of 09:40:58Z read both train branches
DECISION, idle 9.2 h and 8.7 h.

**The cause and its fix:** kb/Work PB7120. The logs' first lines were overwritten by the runner's own lines:
kb/Work PB7122.
