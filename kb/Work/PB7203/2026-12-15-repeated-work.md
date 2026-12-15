# Repeated work after a red gate, 2026-12-01 .. 2026-12-15

Read-only measurement. Scripts and raw extracts: `_work/pairs.py` -> `_work/pairs.json` (build-local run records) and
`_work/trains.py` -> `_work/trains.json` (train lane). The owner's requirement it measures against: after a fix, re-run only
what failed plus what the fix touches; very few fixes need a full end-to-end run.

## Where the gate records live

| Record | Where | Retention | Writer |
|---|---|---|---|
| build-local run directory: `verdict.json` (verdict line, per-target `runs[]`, `timings`, `keys`, `reused_from`, `audit_reds`) | `<worktree>/TestResults/build-local/<n>-<stamp>Z/` | **the last 5 runs per worktree** (`scripts/gate_runs.py` KEEP_RUNS = 5); deleted with the worktree | `scripts/gate_runs.py` (RUN_ROOT, VERDICT_FILE) |
| train gate logs (one per gate, the verdict line at the end) | `E:/COBOL-coord/logs/train-lane-<train>[-b<k>|-c]-gate<n>.log` | kept (406 since 12-01) | train lane |
| train journals (`planned`, `built`, `gate-read` with `class`, `minutes`, `failed`, `checks`, `findings`) | `E:/COBOL-coord/train-lane/<account>/trains/<id>.jsonl` | 11 mythos + 3 operator journals (journals began 2026-12-13); older trains are in the retired `history.jsonl` (786 + 8 lines) | `train_state.py` |
| train summary | `E:/COBOL-coord/train-runs.jsonl` (258 lines), `train-measurements.jsonl` (37, last 2026-10) | kept | train lane |
| merge-group runs | GitHub merge queue | n/a | CI |

What follows from the retention: **an implementer's, finisher's or hand gate is measurable only while its worktree exists and
only for its last 5 runs.** 81 verdict records exist across all live worktrees today: 44 GREEN, 22 RED, 11 LEG-1 GREEN, 1 LEG-1
RED, 3 NOT RUN (toolchain, host-exhausted, driver). The 11 red->next pairs below in 2026-12-01..15 are the observable sample,
not the population. The population of non-train gates is UNVERIFIED: no store keeps it.

## A. Train lane (complete record)

`python scripts/orchestrator/lane_measure.py --account <a> --since 20261201T000000Z` (read-only, run this session):

```
mythos: 172 trains built (179 records): 118 green, 51 red, 3 with no outcome
  230 gates {'GREEN': 137, 'RED': 79, 'NONE': 13, 'HUNG': 1}: 108.5 gate-h, 50.9 not green
  attribution: 51 subset gates, 23.6 h, 18 green; 0 probes; 43 named with no control probe
operator: 5 trains built (7 records): 3 green, 2 red, 0 with no outcome
  5 gates {'GREEN': 3, 'RED': 2}: 1.3 gate-h, 0.3 not green
  attribution: 0 subset gates, 0.0 h, 0 green; 4 probes; 0 named with no control probe
```

1. **Attribution by whole-population re-run: 51 subset gates, 23.6 gate-hours** (mythos). After a train goes red the lane
   bisects it (`-b<k>` subsets) and each subset re-runs the WHOLE population of every target to find which member owns the red,
   although the red was already named down to its cases. DESIGN-landing-pipeline.md rule 2 ("The unit of re-observation is
   the case", line 82) and rule 3 ("A red names a member only against a control", line 86) say this should be a run of the
   failing cases per member plus one control at the base. 43 members were named with no control probe at all. Of these 23.6 h,
   the work the fix-or-attribution could not have affected is everything but the failing cases: effectively all of it
   (failing-case runs are seconds to minutes). **Repeated work: ~23.6 gate-hours** (upper bound; the per-member failing-case
   cost is not recorded, UNVERIFIED but small).
2. **The re-gate after a red train.** 52 red trains (not counting subsets) since 12-01; for 29 of them the next train that
   carried one of their members has a verdict line (`_work/trains.json`):

   | What the next train re-ran | Trains | Gate-minutes (capped at 120 each) |
   |---|---|---|
   | Conformance re-ran in full although Conformance was NOT the red target | 12 | 466 |
   | Conformance was red and re-ran | 5 | 344 |
   | Conformance reused (keys up to date) or the gate stopped at preflight/generation | 12 | 143 |
   | **total** | **29** | **953** |

   17 of 29 re-ran Conformance AND Unit in full; 6 reused Conformance. Only 9 of the 29 next trains carried the same member
   set: the rest were new trains with other members, on a newer base, so every target key changed and the whole population
   re-ran by construction. **This is the main mechanism: a train re-gate is built on the current main, so a main merge, not
   the fix, decides what re-runs.** Example (journal `train-lane/operator/trains/20261214T234635Z.jsonl` seq 5 and
   `.../20261215T052303Z.jsonl` seq 5): suite85-portable-residue went RED in 7.4 min on one audit (`audit::POINTS RECORD 85`, a
   REFUSED portability lint finding in one case file). Its next train gated 26.3 min of whole population. The member's diff
   between the two gated heads (`git diff --shortstat cfd881b67f 7ec710fa7a`) is 3086 files, +9311/-4263, 95 commits,
   2904 of the files under `conformance-suite/wiseowl`: almost all of it main merged in, and the base moved b0f215360d ->
   23c8132286 (3036 files). The owner's rule would have re-run the one audit plus the cases the fix touched.
   **Repeated work (lower bound): the 466 min of Conformance re-runs where Conformance was not red**, provided the fix and
   the base move did not touch the compiler. Whether each fix touched the compiler is UNVERIFIED per pair (the train journals
   before 12-13 do not record member heads). Upper bound: all 953 min less the failing targets.
3. **13 NONE and 1 HUNG train gates** (lane_measure): gates that produced no verdict and were re-gated (`regate` events: 12 in
   `train-lane/mythos/history.jsonl`, e.g. `run 000001-20261201T194645Z read NOT RUN [toolchain-unread]`). Their minutes are
   inside the 50.9 not-green gate-hours; per-gate minutes are not separated in the tool's output (UNVERIFIED).

## B. build-local re-gates outside the train lane (the observable sample, 11 pairs)

| Worktree | Red run -> next | What was red | Red run spent (s) | Fix (`git diff --shortstat red..next`) | What the re-gate re-ran | Re-gate wall (s) | Could the fix affect the re-run? |
|---|---|---|---|---|---|---|---|
| acct1-pb6908 | 000001-20261208T061607Z -> 000002 | Unit (2 tests; Conformance/RepoDrift/Characterization GREEN, all ran) | 428 | 14 files +237/-87: `src/WiseOwl.Cobol.Lowering/*`, `Backend.CSharp/Printing/CSharpStmtPrinter.cs`, docs, kb, DEVLOG | Conformance 30,516, Unit 45,662, RepoDrift 330, Characterization 39 (reds first) | 349 | yes: compiler change; full re-run justified |
| agent-a108ceecc54a082af | 000001-20261215T043851Z -> 000002 | SELF-TESTS (an audit beside preflight); NO POPULATION RAN | ~1,370 (audits 795, preflight 426, build 147) discarded | 3 files +71/-4: `scripts/selftests/orchestrator/jobs/test_job_lease.py`, kb, DEVLOG | every audit again + Conformance 31,135, Unit 46,217, RepoDrift 355, Characterization 39 | 1,377 | population: never ran at the red, so once is owed; the re-run of the GREEN audits and preflight (354 + 440 s) is repeated work |
| agent-a7f337da7699695b9 | 000001-20261215T024538Z -> 000002 | COMMENT HISTORY ADDED audit; NO TEST RAN | ~975 (audits 475, build 318, slot 182) | 1 file +4/-4: `scripts/selftests/orchestrator/train/test_train.py` | every audit (1,599 s incl. 952 s waiting for a check slot) + Conformance, Unit, RepoDrift | 1,602 | audits other than comment-history: no |
| agent-a7f337da7699695b9 | 000003-20261215T033055Z -> 000004 | SELF-TESTS; Conformance and Unit reused from a train run | 1,115 (852 waiting on audits) | 1 file +53: `kb/Work/PB7191.md` | every audit again; population reused (all keys up to date) | 312 | no: a kb note; only the red self-test needed re-running |
| agent-a89305ee41a9153a2 | 000001-20261215T002401Z -> 000002 | COMMENT HISTORY ADDED; INERT LANE; BUILD TARGETS; NO TEST RAN | ~1,200 (build 733, audits 469) | 5 files +52/-48: `scripts/git_batch.py`, `scripts/prune_worktrees.py`, design doc, kb, DEVLOG | every audit (1,912 s incl. 1,549 s waiting) + RepoDrift 355 (Conformance/Unit reused) | 1,941 | the reuse worked for the population; the GREEN audits re-ran |
| wf_719c2b9f-32b-1 | 000001-20261208T171234Z -> 000002 | RENDERED VIEWS audit; NO TEST RAN | ~350 | 1 file +1: `tests/WiseOwl.Cobol.Tests.Unit/NumericCarrierStoreDriftTests.cs` | full population (595 s tests) | 717 | population owed once (never ran); GREEN audits re-ran (322 s) |
| suite85-computer-name | 000001-20261214T185804Z -> 000002 | COMMENT HISTORY ADDED; SELF-TESTS; the exclusive stage STOPPED | ~1,030 | 2 files +74/-74: a harness selftest, a design doc | NOT RUN [host-exhausted] after 1,369 s drift stage, 1,915 s audits | (no verdict) | a wasted gate: nothing read back |
| suite85-nonportable-causes | 000002-20261214T232719Z -> 000003 | SELF-TESTS beside the test hosts: hosts STOPPED, results "partial and NOT measured" | ~1,600 (tests 436 discarded) | 28 files +1668/-190, 23 commits incl. a main merge | full population + BuildGraph | 2,825 | yes, via the main merge |
| E:/COBOL (main checkout) | 000026-20261209T052941Z -> 000027 | LINE ENDINGS audit | 6 | none (same head re-gated) | every audit + population, which went RED again (SELF-TESTS) and was STOPPED (222 s tests discarded) | ~520 | re-gate at an unchanged head (CLAUDE.md "Do not redo work whose inputs did not change") |
| E:/COBOL (main checkout) | 000027 -> 000028-20261209T053622Z | SELF-TESTS; hosts STOPPED (partial, not measured) | ~520 | 1 file +1/-1: `scripts/gate_host.py` | full population (309 s tests) + every audit (297 s) | 358 | no: a gate-script line cannot change Conformance or Unit results |
| train-20261215T002348Z | 000001-20261215T003318Z -> none | GENERATED TARGET (conformance-suite generate.py REFUSED a case) | ~530 audits | (train; re-gated as a new train) | see A | | |

Sample totals (s; from `timings` in each `verdict.json`):

- Re-gates in the sample: 10 with a next run, 9 with a verdict, 12,951 s of wall (3.6 h).
- **GREEN audits and self-tests re-run after a fix that touched only one audit's input:** 297 + 354 + 1,599 + 1,912 + 322 +
  297 = 4,781 s of audit wall, of which 3,620 s was waiting for a check slot (PB7192 `CHECK_POOL` 2). About **1.3 h**.
- **Population re-run that the fix could not have affected** (the population had passed or been reused before, and the fix
  touched no compiler or test input): pair 000027->000028 (309 s). Pairs where fail-fast STOPPED a running population
  (agent-a108, suite85-nonportable-causes, COBOL 000027) discarded 222 + 436 s + an unmeasured preflight that was then re-run
  in full: about **0.5 h**.
- **Gates with no verdict** (host-exhausted): suite85-computer-name 000002, ~55 min of drift stage and audits read nothing back.
- **One re-gate at an unchanged head** (COBOL 000026 -> 000027).
- Pairs where the full re-run was justified (compiler change, or a main merge): acct1-pb6908, suite85-nonportable-causes.

## Totals

| Source | Gate-minutes re-running work the fix could not have affected | Basis |
|---|---|---|
| Train attribution subsets (whole population per bisect half) | **~1,416 min (23.6 h)** | lane_measure.py, measured |
| Train re-gates: Conformance re-ran where Conformance was not the red | **>= 466 min** (lower bound; per-pair compiler-touch UNVERIFIED); <= 953 min | `_work/trains.json` |
| Train gates with no verdict (13 NONE, 1 HUNG) re-gated | inside the 50.9 not-green h; not separable (UNVERIFIED) | lane_measure.py |
| build-local sample: GREEN audits re-run | ~80 min (60 of it slot waiting) | `_work/pairs.json` |
| build-local sample: population re-run or discarded by fail-fast | ~30 min | `_work/pairs.json` |
| build-local sample: gate with no verdict | ~55 min | `_work/pairs.json` |
| **Measured total** | **~2,050 min (~34 gate-hours) at the lower bound** | of 109.8 train gate-hours in the window |

The build-local figures are a sample (the store keeps 5 runs per live worktree); the true non-train figure is UNVERIFIED and
larger.

## The mechanisms that cause it (where the owner's rule is not built)

1. **A train re-gate is a new train on the newest main** (`train_lane.plan`, scripts/orchestrator/train_lane.py:480): the base
   moves, every target key changes, and the whole population re-runs. What the fix touched does not enter the decision.
2. **Attribution re-runs the whole population per subset** (`-b<k>` gates) instead of the failing cases per member against
   a control (design rules 2 and 3, DESIGN-landing-pipeline.md:82-89). 43 members named with no control.
3. **build-local re-runs every audit and self-test** on each run. Reuse exists only for the test targets (keys,
   `reused_from`, "up to date", PB4333 program differential carrying byte-identical cases); audits have no key.
4. **Fail-fast discards a running population** when an audit beside it goes red ("STOPPED its hosts: NO POPULATION RAN" /
   "partial and NOT measured"), so the next run pays for the population again even when the fix touched only the audit's
   input.
5. **A gate can end with no verdict** (NOT RUN host-exhausted, toolchain-unread, driver; HUNG), and the lane re-gates the
   whole thing.
6. **No store keeps non-train gate history** past 5 runs per worktree, so repeated work in implementer, finisher and hand
   gates cannot be measured (design rule 9, "The lanes measure themselves", DESIGN-landing-pipeline.md:100, is met only for
   the train lane).
