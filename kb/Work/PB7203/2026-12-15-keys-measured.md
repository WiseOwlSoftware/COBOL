# PB7203 — the key rule replayed on the recorded gates (build step 6, measurement f)

The repeated-work addendum (`2026-12-15-repeated-work.md`) measured about 34 gate-hours re-running work a fix could not
affect. This addendum replays the records it read under DESIGN-pipeline.md 5.2's rule, as built at step 6
(`scripts/pipeline/keys.py`, `scripts/pipeline/impact.py`): what the rule would have re-run after each red, against what the
gate re-ran, and whether the rule selects the five reds that made DESIGN-test-build-ci.md 3.13 remove impact selection.
Read-only: git, the recorded verdicts (`_work/pairs.json` of the earlier addendum), the train journals and gate logs, and
`gh pr view` for the incidents' heads. The replay script is `E:/COBOL-coord/scratch/acct1-design/_work/replay_keys.py`
(copied there from this session's scratch), its output `replay.json` beside it.

## How a pair is replayed

For a red at head R and the next gate at head N, each test target is decided against every REFERENCE whose results the
store would hold at keys: R itself, for a target whose population ran there (a target never observed at R has no
observation to carry); main's commit that N's branch held when the next gate started (a landing publishes its passes at
its keys, DESIGN-test-build-ci.md 3.14.14); and, for a train, the member's own validated head (5.1: validate runs at the
subject's head before integrate). The target takes the least run of its references, by `impact.impact` over the paths that
differ (`none` < `floor-family` < `capture` < `whole`). A generated dependency moves its dependents only when its output
digest moved, read from the verdict lines (`conformance-suite ... (output <digest>)`). Audits have no declared key in this
step: an audit carries only at an unchanged tree. Seconds are the next gate's recorded host walls (`runs[].wall_s`) and
audit phase (`timings.audits_s`); a `capture` decision costs what the gate's own program differential cost (the same
narrowing) where that gate carried, else the floor family's measured share (387.7 of 574.5 s, 3.14.13) plus the capture
(90.4 s).

The targets file is today's (`scripts/build_targets.json` at this branch's head) for every pair, including the October
incidents, whose paths still classify (`src/` is `@build` for every test target, and a path no differential class names is
`everything`).

## A. The five reds of 3.13: every one selected

| Incident | Pull request | Branch diff (merge base with its PR base .. head) | Red | Its target under the rule |
|---|---|---|---|---|
| I14 | #548 | 26 paths: `src/WiseOwl.Cobol.Compiler`, `src/WiseOwl.Cobol.Runtime`, suite cases | pb53/pb72 goldens (Conformance) | conformance **whole** (the runtime is `everything`) |
| I17 | #602 | 37 paths: `src/WiseOwl.Cobol.Compiler`, suite cases | DiagnosticPositionTests (Unit) | unit **whole** |
| I25 | #716 | 13 paths: suite cases, `tests/WiseOwl.Cobol.Tests.Conformance`, `scripts/spec` | the CCVS85 NOT-only SIZE ERROR programs (NIST, the floor family) | conformance **whole** (the harness is `everything`) |
| I29 | #880 | 50 paths: `src/WiseOwl.Cobol.Compiler`, `tests/WiseOwl.Cobol.Tests.Conformance`, suite cases | 11 Conformance cases | conformance **whole** |
| I31 | #894 (and #896 queued behind it) | 30 paths: `src/WiseOwl.Cobol.Runtime`, `tests/WiseOwl.Cobol.Tests.Unit` | RunUnitStateDriftTests (Unit, reflection over the runtime) | unit **whole** |

Each red's target is selected whole. The impact map missed them because it guessed a test's reads from recorded coverage
(a reflection sweep, a stale map, a props bump that dropped the method reach). The key reads the target's DECLARED inputs,
and every one of these changes touched `@build` (`src/`, `Directory.Build.props`) or the test project, which every case of
the target reads. The 48-verdict sample's twelve reds outside their own tests need their heads from the review's raw
records (`E:/COBOL-coord/scratch/w-pl1/`, M1 `rows.json`); they are owed by section 9's replay and are not replayed here.

## B. build-local re-gates (the observable sample, 10 pairs with a next run)

| Pair | Red | Decided (conformance, unit, repo-drift, characterization) | Population host-s, gate → rule | Audits s, gate → rule |
|---|---|---|---|---|
| acct1-pb6908 1→2 | Unit (2 tests) | capture, whole, whole, whole (a compiler fix) | 568 → 568 | 203 → 203 |
| agent-a108 1→2 | SELF-TESTS; no population ran | none, none, whole, none (carried from main: the branch reads none of their inputs) | 1,534 → 6 | 355 → 355 |
| agent-a7f337 1→2 | COMMENT HISTORY ADDED; no test ran | none, none, whole, none | 415 → 6 | 1,599 → 1,599 |
| agent-a7f337 3→4 | SELF-TESTS (population already reused) | none, none, none, none | 0 → 0 | 297 → 297 |
| agent-a89305 1→2 | COMMENT HISTORY, INERT LANE, BUILD TARGETS | whole, whole, whole, none (`scripts/git_batch.py` is a Unit input) | 7 → 7 (the gate reused them already) | 1,912 → 1,912 |
| wf_719c 1→2 | RENDERED VIEWS; no test ran | whole ×4 (the branch's 160 paths; the population was never observed) | 1,344 → 1,344 | 322 → 322 |
| suite85-computer-name 1→2 | COMMENT HISTORY, SELF-TESTS; stopped | whole ×4 (981 paths vs main) | 356 → 356 | 1,915 → 1,915 |
| suite85-nonportable-causes 2→3 | SELF-TESTS; hosts stopped | whole ×4 (a main merge, 1,474 paths) | 1,307 → 1,307 | 2,120 → 2,120 |
| COBOL 26→27 | LINE ENDINGS; same head re-gated | (no population ran in either) | 0 → 0 | 268 → **0** (the tree is unchanged: every audit carries) |
| COBOL 27→28 | SELF-TESTS; hosts stopped | whole ×4 (the stopped population left no observation) | 699 → 699 | 297 → 297 |
| **total** | | | **6,230 → 4,294 host-s** | **9,288 → 9,020 s** |

So in this sample the rule removes the population runs a branch never touched (agent-a108, agent-a7f337: about 32
host-minutes, carried from main's published passes) and the re-gate at an unchanged tree. It does NOT remove:

1. **The audits (9,020 s of 9,288).** No audit has a key in this step, so every audit re-runs whenever the tree changes,
   which is the addendum's "GREEN audits re-run" waste unchanged. 3,620 s of it was waiting for a check slot (PB7192). The
   lever is the audit family's declaration: each audit's reads traced as the self-tests' are (3.14.10), plus its git
   inputs for the base-scoped ones. Until then an audit's floor is the tree.
2. **A population stopped before it ended** (COBOL 27→28, suite85-nonportable-causes, agent-a108's preflight). The old gate
   records a target's pass whole or not at all. The per-observation store keeps each case that ended at its key, so once
   the gate records per case, a stopped population's finished cases carry: the waste the addendum counted as about 0.5 h
   ("discarded by fail-fast") goes, except the cases running at the stop. This replay cannot see which cases had ended, so
   it charges them whole.
3. **A floor coarser than what its cases read.** `unit` and `repo-drift` declare `conformance-suite/` whole and RepoDrift
   every population input, so a points record, a suite case or a script moves every Unit or RepoDrift case (agent-a108 and
   agent-a7f337 re-run RepoDrift; the trains below re-run Unit for points records). Narrowing those targets by class is the
   next family after the audits (5.2: "family by family").

## C. Train re-gates with recorded heads (the journals since 2026-12-13)

| Red train → next | Red | Next gate | Member's fix | Decided | Rule |
|---|---|---|---|---|---|
| 20261214T234635Z → 20261215T052303Z (suite85-portable-residue) | POINTS RECORD 85 at 7.4 min, no population | 26.3 min, whole | one case file, its points and status-read records, two DEVLOG entries (with a main merge: 3,086 paths) | against the member's own validated head, 1 path differs (`scripts/spec/data/cite-resolve-baseline/...`, a generator input): conformance-suite generates (its output decides), repo-drift whole | **RepoDrift and the generation** in place of 26.3 min of whole population, if the generation's output did not move (the generator does not read that baseline; its declared input is `scripts/spec/` whole). Taken as moved, the rule runs conformance, unit and repo-drift whole, as the gate did |
| 20261215T091144Z → 20261215T103110Z (suite85-points-x-xii) | POINTS RECORD 85 at 3.6 min, no population | 23.1 min, whole | one points record | the train's tree IS the member's validated head (0 paths) | **nothing**: every target carries from the member's own validation; 23.1 min saved |
| 20261215T100617Z → 20261215T112755Z (suite85-points-vi-data) | POINTS RECORD 85 at 4.7 min | 12.2 min, whole | three points records | 0 paths from the member's validated head | **nothing**; 12.2 min saved |

The member's own re-validation after its fix (the gate that set it READY) is the one that ran what the fix touched: a
points record moves conformance's floor family (`uncarried`), and the whole of Unit and RepoDrift (item 3 above), and
nothing else; the population of the red train never ran (its audit stopped it), so it owed that run once.

The 52 red trains before 2026-12-13 (29 with a next train, `_work/trains.json`) have no recorded heads, so they cannot be
replayed per pair. Their mechanism is the one the three above show: the next train was gated on the newest main, so a main
merge, not the fix, decided what re-ran (addendum A.2). Under 5.1 the member is validated at its head and the train carries
every key the member's validation or main's landing already holds; the re-gate runs only what main's movement and the
member's change together moved. The 466-to-953 gate-minute range of A.2 is the bound; the share the rule removes is not
measurable without the heads (UNVERIFIED).

## D. Attribution by probe in place of whole-population subsets

Since 2026-12-01 the mythos lane bisected 22 red trains into 46 subsets (62 members in all; `train-lane/mythos/history.jsonl`
`bisect` events), 23.6 gate-hours of whole populations (addendum A.1). The probes the lanes did run (10 in the journals since
2026-12-13: a probe of the failed checks at one tree) took 1.9 to 5.2 minutes, median 3.0. Rule 3's attribution is one probe
at the base and one with each member: 62 + 22 = 84 probes, about 84 × 3.0 = 252 minutes, against 1,416. **About 19.4
gate-hours of the 23.6 go**; the rest is the probes, which run in the governor's probe class.

## E. What the measurement changes in the design

Recorded in DESIGN-pipeline.md 5.2 in the same change:

- a re-validation's references are every validation the store holds at a key (the red run's finished cases, the
  subject's own validated head, main's published landing), not only the run before it: the train re-gates above carry
  from the member's validation, and the build-local pairs from main's;
- a stopped run's finished cases are observations at their keys and carry; only the cases running at the stop re-run;
- the audits and the floors of Unit and RepoDrift are the measured residue, in that order: 9,020 s of audits and the whole
  of Unit for a suite-only change in this sample.
