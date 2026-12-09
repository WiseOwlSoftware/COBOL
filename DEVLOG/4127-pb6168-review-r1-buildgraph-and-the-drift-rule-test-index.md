## Entry 4127 — 2026-11-28 21:22 PST — PB6168 review R1: buildgraph and the drift-rule test index know `closed`, the architecture review names the closed mechanism, and PB6206 is filed

PB6168 (C# 15 `closed` hierarchies, wave 1) landed in DEVLOG 4069. Its branch review round 1
(lane-review-closed-hierarchies-wave1-r1-254) found two more things, and that fix never reached main:

- R1-1 (medium): the R0-0018 ConditionBinder row of `docs/rearchitecture/DESIGN-architecture-review.md` still called
  BoundCondition "the §8.5 union", and `.claude/skills/architecture-review/SKILL.md` still planned C# 15 unions. Both now
  name `closed` as the mechanism (§8.5).
- R1-2 (lead): two more tools had their own C# modifier vocabularies without the keyword. `scripts/buildgraph.py`
  `FIRST_TYPE` and `TYPE_DECL` missed a top-level `closed` type, so a test-helper file that declares one linked to none of
  its users. `scripts/spec/drift_rules.py` `test_types` did not count a `closed` test base as abstract. Both now know
  `closed`, and kb/Work PB6170 (one modifier vocabulary) lists the ten places across six tools.

Also filed: kb/Work PB6206 (defect, tooling/orchestrator). The landing lane never retried a chain predecessor after its
conflict finisher's new head was reviewed CLEAN, so PR #2063 sat outside the merge queue and held two branches at exit 15
for over two hours.

The finisher merged origin/main (ca3d376210). One conflict, in the R0-0018/R0-0019 rows of DESIGN-architecture-review:
the ConditionBinder row keeps the `closed` wording, and the SetBinder row takes main's landed SET dispatch
(PB2314, PB2155).

