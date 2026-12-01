## Entry 4233 — 2026-12-01 08:37 PST — R2 batch 4ga (runtime-io-6, runtime-control-1, runtime-control-2) filed as PB6605-PB6609, PB6611

R2 batch 4ga at pin 9e65164eb (Workflow wf_2f97ce0e-882, 166 agents) is COMPLETE: 15 pairs, 8 upheld, 2 refuted,
10 already tracked, 7 invalid, 87 leads. `file_census_notes.py --r2` filed the 8 upheld findings as PB6605-PB6612.
PB6610 and PB6612 share their mechanism with PB6609 (the PagedFile extract) and PB6611 (one edited-tree/meta-root
landing), so they are folded in as addenda to those notes and their ids go unused. PB6608 is a defect: CALL through a
program-pointer resolves the held name from the caller's scope. Its cost record (10.1 M tokens: Sonnet 9.2 M, Opus
0.9 M) is appended to `model_rules.json` `cost.r2.batches`.

