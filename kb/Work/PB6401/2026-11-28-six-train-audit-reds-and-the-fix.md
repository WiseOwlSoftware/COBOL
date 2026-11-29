## 2026-11-28 - six train gates RED on audits, and the fix that landed (filed as PB6403, merged into PB6401)

**More evidence (2026-11-28/29 UTC, gate logs in `E:/COBOL-coord/scratch/train-20261129T010941Z-gate*.log` and
`train-20261129T013226Z-gate*.log`).** Two trains went RED six times on gate AUDITS before any test ran, each a slip one
member branch carried and could have seen in seconds, each fixed by the operator on the train branch:

- train 20261129T010941Z run 000001: RETIRED NAMES (`kb/Work/PB2683.md:64` spelled the old project prefix);
- train 20261129T013226Z run 000001: LINE ENDINGS (a Python writer without `newline=`,
  `scripts/selftests/arch/compare_oracle/test_compare_oracle.py:32`); then CODE CITATIONS (16 bare design-doc section
  references in `scripts/arch/census.py` and others); run 000002: BUILD TARGETS
  (`tests/WiseOwl.Cobol.Tests.Conformance/ParseOracleDriftTests.cs:101` spelled `TestRepo.Root` with no judgment).

The mechanism was wider than step 8's list: the gate's audit set (`scripts/gate_audits.py` AUDITS) had no entry point that
runs it alone, so no READY could prove it; and since PB6398 a RED train bisects by halves, so an audit red (which names its
path, and so is attributable for free) would cost about log2 N gates and drop a member at the end of them. Severity is
MAJOR by this evidence: each slip cost a train its gate start and every member its landing time.

**The fix (branch of this file).**
1. `python scripts/gate.py --audits-only [--base <sha>]` (`gate.audits_only`): the gate's audit phase alone, through the
   same `Host.lane`, `gate.audit_change` and `Host.audits` over `gate_audits.AUDITS` (no copy), with its own verdict line
   `=== GATE AUDITS: GREEN|RED — ... ===` (`gate_audits.AUDITS_VERDICT`).
2. READY requires it GREEN: `.claude/agents/cobol-implementer.md` step 8, the dispatch-spec template, the report template's
   Gate section, MANDATORY-PRACTICES T1.
3. `train.build` runs it on the merged train before the gate (`train.gate_audits`, `parse_audits`, `audit_offenders`) and
   drops each member whose changed path a red audit names (through PB6398's `mark_red`: its report turns SPLIT under `## Train audits RED`), rebuilding the train without it; a red no member explains is the
   gate's. This also keeps an audit slip's fix on the MEMBER branch rather than the train branch (the audit half of PB6402's
   second effect); a test red found by the gate still is not.
4. `train.release` writes the gated tip as the report's HEAD and lists the commits made on the train after its build (the
   operator hand-fixed both trains' reports on 2026-11-29: report HEAD 5c2a5376 vs tip f3feadae65, 497a2929 vs 0882b3a8;
   the survey held each IN FLIGHT or DECISION, never WAITING FOR REVIEW).
5. Drift test `scripts/selftests/gate/test_audits_only.py`; train cases 100-120 of
   `scripts/selftests/orchestrator/train/test_train.py`.

**Sites:** `scripts/gate.py#audits_only`, `scripts/gate.py#audit_change`, `scripts/gate_audits.py#AUDITS_VERDICT`,
`scripts/orchestrator/train.py#build`, `scripts/orchestrator/train.py#mark_red`, `scripts/orchestrator/train_lane.py` (docstring), `scripts/orchestrator/train.py#audit_offenders`, `scripts/orchestrator/train.py#release`,
`.claude/agents/cobol-implementer.md`, `.claude/skills/workstream/templates/dispatch-spec-implementer.md`,
`.claude/skills/workstream/templates/implementer-report-template.md`, `.claude/skills/workstream/templates/MANDATORY-PRACTICES.md`,
`.claude/skills/workstream/references/rolling-wave.md`, `docs/rearchitecture/DESIGN-orchestrator-loop.md`,
`scripts/selftests/gate/test_audits_only.py`, `scripts/selftests/inert_lane/test_wiring.py`,
`scripts/selftests/orchestrator/train/test_train.py`
