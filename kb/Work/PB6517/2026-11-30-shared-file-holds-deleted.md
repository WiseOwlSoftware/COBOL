## 2026-11-30 - the shared-file holds are deleted (fix direction item 2 landed)

Owner, 2026-11-30: "the merge process should handle multiple independent changes to the same file. Only if the
changes overlap will work be needed."

**Landed on branch pb6517-no-file-hold:**
- `plan_wave.py`: running work holds a group only by `inflight.hold` (a shared member). `inflight.file_hold` is deleted.
  The pack step's `held=` uses the same rule.
- `dispatch_ledger.in_flight_overlaps`: a dispatch is refused only on a shared note or a shared member.
  `make_dispatch_specs.py` now passes each group's members.
- `train.select_train`: the train is the first N READY branches, with no file-disjoint rule. `Ready.files`,
  `work_files`, `REGISTER` and `train.changed` are deleted. `build`'s real merge, which drops a member that conflicts,
  is the one overlap test.
- Self-tests: `test_overlap.py` case 040 pins that `file_hold` is absent, and case 010 shows that a whole-file claim
  on `Directory.Build.props` renders. `test_planner.py` cases 113, 169, 175 and 188 expect a hold only on the same
  member. `test_train.py` case 020 pins that `Ready` has no file set.
- Docs: DESIGN-orchestrator-loop (the partition paragraph, 17.1, 17.3) and MANDATORY-PRACTICES O2 and T1. PB6357's
  addendum `2026-11-30-no-file-hold.md` covers item 2.

- A shared PROSE unit never holds (`source_units.PROSE`/`is_prose`, read by `inflight.hold`). A Markdown section is
  a whole table or chapter; after the file rule was gone, Table 7 of VERSION_CHANGE_REFERENCE.md, DESIGN-architecture-review
  §8.3 and a note's body still held about a hundred notes. `test_overlap` case 040 pins it.

**Still open:** fix direction items 1 and 3. Item 1: a DECISION or STOPPED branch's claim is foreign only while an
agent works on it, and otherwise it is absorbed (PB3528). Item 3: the survey prints the planner's hold reason instead
of "the next wave plans it". Also open: the drift test that no DECISION row older than one wave is held only by idle
branches. With file holds gone, only a shared member can still hold a DECISION row.

**Branch review round 1 (FINDINGS 1, E:/COBOL-coord/scratch/review-pb6517.jsonl), answered on the branch:**
- R1-1 (high): a train member whose merge conflicts was dropped without marking, so it stayed READY at a tip that
  conflicts with every later train, and no finisher was ever planned for it. With file holds gone this case is
  common. `train.build` now hands each conflict drop to `conflict` (default `mark_red` under
  `## Train merge CONFLICT`, MERGE_CONFLICT_SECTION). The report turns SPLIT, the planner plans its finisher, and
  the finisher merges main and resolves the overlap. `test_train` case 050 asserts the dropped member turns SPLIT and
  the merged ones stay READY.
- R1-2 (low): the leftover "file-disjoint" text in train.py, test_train.py and model_rules.json is rewritten.
- R1-3 (low): MANDATORY-PRACTICES O2 and the check_practices O2 comment name the prose exemption.
