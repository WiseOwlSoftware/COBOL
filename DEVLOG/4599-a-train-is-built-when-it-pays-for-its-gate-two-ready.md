## Entry 4599 — 2026-12-09 17:13 PST — A train is built when it pays for its gate: two READY branches, or one that has waited its bound

The train lane built a train whenever a gate slot was free, so 135 of 204 trains since 2026-11-28 carried one branch and paid a whole-population gate for it. `train.train_due` is now the one rule of when a train is built: N READY branches fill it, two or more form one, and ONE branch goes only after `train.lone_wait_min` (40 min). A branch whose diff is only kb/, DEVLOG/ and docs/ (`train.branch_docs_only`) waits `train.docs_lone_wait_min` (120 min) alone, and rides any train with a second branch, so docs landings batch into one train and one gate.

The bounds come from `train-runs.jsonl` (208 trains): gap between consecutive trains has median 42 min, p75 73, p90 157. 40 min is about the median gap, so a partner arrives about half the time; 120 min lies between p75 and p90. Both are finite, so a lone branch never waits forever. Both live in `model_rules.json` `train` with their measurement (`wait_source`).

The free-gate-slot trigger and `train.max_wait_min` are deleted with the `slot_free` effect; `train_lane.plan` calls `train_due` and nothing else decides. Self-tests (`test_train_lane.py`): one young READY branch waits; two form a train with one gate; a lone branch goes past the bound and a month-old one goes; docs-only branches batch (three young ones make one train, one alone waits the longer bound, one beside a code branch rides its train); `train.docs_only` judges diffs.

kb/Work PB6981. Change 6 of the 2026-12-09 tooling review.

