## The edges settler runs in the gate, PIN GROWTH reads every pin's growth, and each points record carries its inputs

Built on branch `pb7083-settlers-left` (base: train 20261213T002418Z with main and the 72-hour measurement merged), per
DESIGN-landing-pipeline.md sections 5.3 and 5.4.

**Section 5.3, the built settler.** `scripts/settle.py` (`SETTLERS`: the `architecture-edges` row, the drift test's
`RatchetCommand` word for word; `edges_entries`; `MERGED`, `built_for`; `run` with `env`, `spawn`, `may_commit` and
`vstest`, every settler started from `test_population.scrubbed_env`; `filter_refusal` and `_discovery`, the population
guard a filtered settler asks first; `table_findings`), `scripts/gate.py` (`Gate._settle`, called in `Gate._tested` right after the build's timing and
before the audits-known-red check; `Gate._record` writes `settled_from`), `scripts/gate_host.py` (`Host.settle`,
`SETTLE_TIMEOUT_S`), `scripts/gate_verdict.py` (`Outcome.settled_from`), `scripts/gate_runs.py` (`GATED_HEADS`),
`scripts/orchestrator/train_lane.py` (`launch_record`), `scripts/orchestrator/reports.py` (`Report.gate_state`),
`tests/WiseOwl.Cobol.Tests.RepoDrift/ArchitectureEdgesDriftTests.cs` (`WriteIfChanged`). Where the design was silent:
the gate settles before it fixes the head it measures, waits for the first audits only when there is something to
commit, and records the settle commit as `head` with the head it began at as `settled_from`; a filtered settler
runs only when `filter_population.check` finds a test its filter names (section 5.3); the settle step comes before the
tracked-file list (section 3.3) and the exclusive stage (section 3.2), so every stage reads the head the gate measures
and the settle commit is measured once. The gate's audits found the
missing scrub and guard (`test_population.py` arm 6 and the filtered-run arm, RED at 9caebdadbd); both are fixed in
`settle.run`, the one place a settler's command starts.

**Section 5.4, the growth audit.** `tests/WiseOwl.Cobol.Tests.RepoDrift/pins.json` (the one declaration),
`RegistryShapeDriftTests` (`PinFiles`, `EveryPinAndBaseline_HoldsEntriesOnly`,
`ThePinDeclaration_NamesFilesAndDirectories_AndReportsAPathThatNamesNothing`), `scripts/pin_growth.py` (whole: new),
`scripts/gate_audits.py` (`AUDITS`, `AUDIT_GROUPS`, `BASE_SCOPED`). At this branch: `=== PIN GROWTH: GREEN — 1705
entr(ies) added in 669 pin file(s) the change touches since eb77445112d6, each with its decision ===`.

**The 72-hour conflicts.** 22 CONFLICT verdicts of 129 landing attempts in [2026-12-10T08:30Z, 2026-12-13T08:30Z)
(`E:/COBOL-coord/land-lane/attempts/`), against the brief's 23: the per-file figures agree (`points-inputs.json` 4,
DESIGN-conformance-suite.md 3, `cite-resolve-baseline.json` 2, `GR-13.18.24.4-2.json` 2); attempt 001537 at 08:17Z
(`docs/DOC_INDEX.md`), 13 minutes before the window, makes 23.

- `conformance-suite/wiseowl/points-inputs.json` is deleted. It was tracked because `coverage.py --check` (a gate audit
  and a landing check, no build) compares each record with what it was measured from. Those values are provenance, not a
  function of the merged tree (a settler recomputing them would call every record current), so each record
  carries them: `{"85": {"points", "text", "catalog", "reading"}}` (`coverage.py`: `RECORD_FIELDS`, `record_text`,
  `read_entries`, `read_record`, `inputs_of`, `reading_digest`, `unmet`, `record`). In all four recorded conflicts
  (attempts 001548, 001552, 001600, 001641) the catalog and reading were equal on both sides and the sides touched
  disjoint tests (1+1, 4+1, 5+145, 140+1), so each merges clean in the new shape. The 2839 records were moved from the
  file's values; `--record` on this build then writes the same 2839 files byte for byte, `--check` CURRENT, `--verify`
  CURRENT over 2839 tests. Readers moved: `scripts/build_targets.json`, `lane_classification.SUITE_RECORDS`, the
  inert-lane slice fixture, DESIGN-conformance-suite.md.
- DESIGN-conformance-suite.md: in all three conflicts two crosswalk branches appended a Stage 4 step at one place, each
  numbering it and stating the map's counts before and after from the same base. Each step is named by what it
  adjudicated, the counts are left to `crosswalk.py` and `suite_status.py --edition 85`, and the status line's snapshot
  became the command that prints it.
- `GR-13.18.24.4-2.json` is a planning matter, not built: both conflicts (attempts 001640, 001654) are the facility
  field's seed, which appended `facility` after `notes` in the row files and so rewrote each `notes` line for its comma,
  meeting a branch that rewrote that row's `notes` (the FORMAT clause work). Both sides are content; nothing is derived.

**Branches in flight that change `points-inputs.json`** (`git log origin/main..<branch> -- <file>`): pb7074-twice,
pb7076-observer-tree, pb7078-lane-stamp, pb7080-decision-owners, pb7081-observe-train, pb7116-driver-every-account,
pb7120-refused-train-stays, train-20261212T190414Z, train-20261213T002418Z, train-20261213T053532Z,
train-20261213T083925Z, w20262477b-gate, w20262479a-locate. Each reaches it only through merges of main and changes
neither it nor any record against its merge base with main, so its next `git merge origin/main` takes the new shape with
no conflict. A branch that adds or edits a 1985 test in the old shape meets a modify/delete conflict on the file, or
merges clean and is refused by the `POINTS RECORD 85` audit, which names each old-shape record. Its finisher runs:
`git rm conformance-suite/wiseowl/points-inputs.json` (when git names it), `dotnet build WiseOwl.Cobol.sln`,
`python conformance-suite/harness/coverage.py --edition 85 --record` (it rewrites every record whole, a conflicted one
included), `git add conformance-suite/wiseowl/points`, `python conformance-suite/harness/coverage.py --edition 85 --check`
(`=== POINTS 85: CURRENT ===`), and commits.

**Witnesses.** `scripts/selftests/settle/test_settle.py` (case j replays the design's merge: both branches lower 18
to 17, the tree holds 16, the settle commit holds 16; case d a caller's test channel kept from the command; case k a
dead filter refused before it writes), `scripts/selftests/gate/test_settle_step.py` (`case_04`: the list is written
once, at the settle commit, and the exclusive stage's host is handed it; it fails when the list is taken first),
`scripts/selftests/orchestrator/train_lane/test_train_lane.py` (`case_105`),
`scripts/selftests/orchestrator/plan_wave/test_planner.py` (the GATE-PENDING case),
`scripts/selftests/pin_growth/test_pin_growth.py` (case f replays the design's 135 to 136 on both branches, true 137),
`scripts/selftests/gate/test_driver.py`, the RepoDrift facts above,
`conformance-suite/harness/selftests/coverage/test_coverage.py` (`case_10b`, `case_20`, `case_22`, which replays
attempt 001548).

**Left, and why.** The status rows of DESIGN-landing-pipeline.md sections 0 and 0.1 (row 5 names `points-inputs.json`)
are the lander's. `GR-13.18.24.4-2.json` is a planning matter above. Siblings filed: kb/Work PB7124 (the semgrep
baseline's count per rule) and PB7125 (the three single-file records every 1985 slice writes).

**Acceptance.** `lane_measure.py` over the seven days after the landing: landing conflicts naming `points-inputs.json`
(4 of 22 before) and the Stage 4 log (3 of 22) to 0; reds on a count two branches both moved, 0.
