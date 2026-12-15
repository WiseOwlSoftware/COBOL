## Entry 4771 — 2026-12-14 16:46 PST — Thirteen held notes examined, five branches abandoned, two lane faults filed

The dry plan of 2026-12-14 held thirteen notes for a written diagnosis (kb/Work PB6983). Each one now has `kb/Work/<id>/2026-12-14-examined.md`, written at the attempt count the planner prints:

- PARTIAL, landed with work left: PB6874 (12), PB6878 (4), PB6894 (10), PB5577 (13), PB6488 (13). Each addendum names what remains and the next slice.
- PARTIAL and now BLOCKED: PB6978 (2). Its construction half needs the node twin of the CALL boundary's string-carrier pair, which PB6979 builds, so the note gets `blocked_by: [PB6979]`.
- TOO BIG group, nothing started: PB6977 and PB6979 (2 each), and PB3289, PB6273, PB6289, PB6319 and PB6466 (1 each). Each rode as an unstarted rider of an overloaded group, and each retry is its own group's lead.

Two of the attempts were lost to the pipeline, and each is filed as a lane defect:
- PB7181: train 20261212T074209Z, which had been bisected, was finished whole and landed as #2731 beside its released subset `-b1` (#2732). PB6874 landed twice under DEVLOG 4708 and 4709, and the landed subset was later gated and reviewed again.
- PB7184: a turn-back job found that main already carried a branch's work, yet ended it READY. Train 20261214T001951Z then spent a 32.8-minute GREEN gate on a branch that adds nothing to main.

Recorded ABANDON decisions, in the form `prune_worktrees.py --apply --abandon` reads:
- `train-20261212T074209Z-b1` (PB6874)
- `worktree-wf_62226f5a-960-1` and `train-20261214T001951Z` (PB5577)
- `pb6642-examine-live-lock-recurrence` and `pb6642-other-account-awaiting` (PB6642): `plannability` already excludes EXAMINE, live-locked and other-account notes.
- `worktree-wf_b67b516c-edd-5` (PB6679): its turn-back job's lease is still held.
- `pb7120-refused-train-stays` (PB7120): superseded by #2767.

The decision for `worktree-wf_c1fd26a7-b58-1` was already on main in `kb/Work/PB7009/2026-12-11-abandon-wf-c1fd26a7-b58-1.md`.

