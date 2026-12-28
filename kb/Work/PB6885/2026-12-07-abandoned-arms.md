# PB6885: the experiment arms that did not land

Each paired run landed one arm and abandoned the other (kb/Work/PB6885/2026-12-07-runs-4-5.md and the earlier run notes). These are the abandon records `prune_worktrees.py --apply --abandon` reads:

- pb6874-set-nodes-b ABANDONED — run 1 (SET): arm A landed as PB6874 (merge 7df05b2855); arm B's locale and IEEE conversions were re-done on arm A.
- pb6873-group-move-k2 ABANDONED — run 3 (group MOVE): x7 landed as PB6873 (merge a4b626386d); k2's IL-order defect is recorded in the run-3 note.
- pb6892-display-q8 ABANDONED — run 4 (DISPLAY): m3 landed as PB6892 (merge 8f80b8f979), with more converted cases and fewer findings left.
- pb6893-stop-r5 ABANDONED — run 5 (termination): t9 landed as PB6893 (merge d9b56bc7a8); r5 was over the size rule, with two high review findings and a red first gate.
