## Entry 4179 — 2026-11-30 08:36 PST — PB6517: a shared file never holds work again: the planner, the dispatch ledger and the train hold only on a shared member

**Why.** On 2026-11-30 `plan_wave.py --drain` planned three finishers for 21 DECISION branches. 113 waiting notes were
held as a "same-file collision with in-flight work", mostly through `Directory.Build.props` (the ABI bump many branches
make) and `docs/VERSION_CHANGE_REFERENCE.md`. PB6357 item 2 (2026-11-28) had turned the owner's "make all known fixes
within one source file at once" into a HOLD on any shared file against running work (`inflight.file_hold`), plus a
render refusal (`dispatch_ledger.in_flight_overlaps`). PB6357 item 1's trains added a third, `train.select_train`'s
pairwise file-disjoint rule. All three contradicted the owner's standing rule (2026-11-02, PB4452; PB5109). The owner
restated it on 2026-11-30: "the merge process should handle multiple independent changes to the same file. Only if the
changes overlap will work be needed."

**What changed.**
- Running work holds a group only by `inflight.hold` (a shared member; a whole-file claim holds nothing), and the pack
  step uses the same rule.
- The dispatch ledger refuses only a shared note or member. `make_dispatch_specs.py` now passes the group's members.
- A train is the first N READY branches. `build`'s merge already drops a member that really conflicts.
- `inflight.file_hold`, `Ready.files`, `train.work_files`, `train.REGISTER` and `train.changed` are deleted.
- A shared PROSE unit (a Markdown section: a whole table or chapter) never holds either (`source_units.is_prose`).
  Without this rule, Table 7 of VERSION_CHANGE_REFERENCE.md alone held about a hundred notes.
- The waiting text says "same-member collision".
- One wave still bundles notes that share a file (item 2's grouping stays).

**Evidence.** Self-tests GREEN: `dispatch_ledger/test_overlap.py`, `plan_wave/test_planner.py` (221 cases),
`train/test_train.py`, `train_lane/test_train_lane.py` and `land_lane/test_detached_runner.py`. `test_overlap` case 040
pins that `file_hold` is absent, and `test_train` case 020 pins that `Ready` carries no file set. PB6517 is `half`:
its survey message and its DECISION-absorbs-DECISION items remain. PB6357 gains addendum `2026-11-30-no-file-hold.md`.

