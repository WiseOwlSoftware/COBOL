## Entry 4561 — 2026-12-09 01:48 PST — The landing lane's survey is one file per account lane

PB6956: `land-lane/survey.json` was shared by both accounts but its rows were judged by `prune_worktrees.live_survey` for the account that ticked, so an account's review lane read the other account's view and passed over its own branches as OTHER ACCOUNT. Re-probe: the note's repro needs both accounts live; the code path was confirmed by reading `land_lane.tick` (writes) and `review_lane.read_survey` (reads through `land_lane.view`), both keyed on the one file name.

Fix at the one place: `land_lane.survey_path(cdir, lane)` names `survey-<lane>.json` (lane defaults to `owner.mine`), and every reader and the writer use it. Siblings swept with a grep for the constant and the file name over `scripts`: `land_lane.rearm`, `view`, `tick`, `review_lane`'s self-test and `next_unit` (through `view`) all moved; the self-tests and the campaign PowerShell test plant the new name. Golden: `test_tick.py` case_030 (written under one lane, empty under the other). Docs: DESIGN-orchestrator-loop section 4.9 table and the sections naming the file.

Targeted tests: land_lane/test_tick.py, landing_driver, owner, test_next_unit.py and review_lane.py --self-test GREEN.

