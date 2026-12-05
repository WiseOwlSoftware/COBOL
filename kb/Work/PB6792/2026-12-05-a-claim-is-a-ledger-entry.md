# PB6792: fixed. A claim is a dispatch-ledger entry both accounts' planners and renderers read (2026-12-05, account 1)

This file stands beside the note (CLAUDE.md rule 8). It closes the note. Branch `pb6792-claims-the-planner-reads`.

The note offered two shapes. Neither was needed in full, because the ledger already does everything a claim needs: the
planner holds every note an unanswered entry names (`held_by_dispatch`), the renderer refuses a second group on such a note
(`in_flight_overlaps`), an entry ends when its notes are terminal or it is released, and stale entries expire after
`STALE_DAYS`. A claim is therefore one more entry, with no new file and no new reader.
- `owner.claim` (CLI `owner.py --claim PB#### --reason "<why>"`) refuses a missing or terminal note and a claim with no
  reason. It takes a wave number from the allocator and records letter `C` with the claimant's lane and `claim: <why>`,
  through `dispatch_ledger.record_dispatch`, which now carries the `claim` field.
- `dispatch_ledger.is_own_claim(entry, lane)` exempts the claimant. `held_by_dispatch` and `in_flight_overlaps` take the
  asking lane: `plan_wave.py` passes `owner.mine`, and `make_dispatch_specs.py` passes the groups file's `account`, which
  it already holds to this process's lane. A caller that names no lane is held by every claim; it never passes one.
- The other account's planner prints "account lane `<lane>`'s claim w<N>c (<why>)" for each held note.
- `owner.py --claims` lists the live claims.
- `docs/rearchitecture/DESIGN-orchestrator-loop.md` section 2.1 documents the claim.

**Measured.** `scripts/selftests/orchestrator/dispatch_ledger/test_overlap.py` case 060 passes 6 of 6 expectations on the fix,
covering:
- the entry's shape;
- the other lane held, with the reason;
- the claimant's own planner and renderer passing it by;
- a lane-less reader held;
- the three refusals;
- release when the notes are terminal.

The file is RED on main's `dispatch_ledger.py`. `test_owner.py` and `test_planner.py` are GREEN.

**Review round 1 (FINDINGS 1, two leads), answered:**
- R1-1: `progress.py` read a claim as NOT STARTED and mailed "release it". It now reads no claim (case 070).
- R1-2: the printed release used the `w`-prefixed slug, which `release_dispatch` does not match. `owner.release_selector`
  gives `<wave><letter>`, and the case releases with it.
- R1-3: a claim on a note the other account already holds is refused, naming the holder.

Case 060 and the new case 070 pass at 25 expectations across the file's 7 cases.
- R2-4 (round 2, low): the claim's held-note check read no reports, so a dispatch its report had answered still
  refused a claim. `owner.claim` now takes the loaded reports, as the planner does (case 065). 8 cases, 27 expectations.
- R3-1 (round 3, medium): `owner.py --claim` died on `import work`, because `scripts/spec` was never on its path; the
  in-process cases passed only because the harness adds it. `owner.py` now adds it, and `test_owner.py` case 070 runs the
  command as a script with no PYTHONPATH (RED on the old file: exit 1 with a traceback; GREEN on the fix).
