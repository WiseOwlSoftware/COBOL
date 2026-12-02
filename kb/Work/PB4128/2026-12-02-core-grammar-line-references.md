# PB4128 addendum (2026-12-02, operator): the grammar regroup left about 45 `CobolParserCore.g4:<line>` references

PB2410 (branch `worktree-wf_dd592772-57f-1`, the PB5575 group) cut `CobolParserCore.g4` from 2,203 lines to 69 and moved its
rules into `Core/CobolIdentification.g4`, `Core/CobolEnvironment.g4` and `Core/CobolProcedure.g4`. Every
`CobolParserCore.g4:<line>` reference past line 69 now points at nothing. The branch re-pointed the ones in the live design
docs to the `File.g4#rule` form, which survives a move:
- `DESIGN-locale-facility.md`: `localeClause`, G1 to G4, `setStatement`.
- `DESIGN-architecture-review.md`: `programUnit`, `specialNameEntry`, `openClause`, the facility arms, `setLocaleStatement`,
  `displayStatement`.
- `DESIGN-frontend-grammar.md` and `VERSION_TEST_MATRIX_DESIGN.md`: `cobolWord`.

`git grep -n "CobolParserCore.g4:[0-9]"` still finds these at the branch head, outside the evidence and version-matrix
records:
- `OO_SLICE_BRIEFS.md` (10), `PHASE4_RECONCILIATION.md` (8) and `PHASE-13-plan-vs-spec-review.md` (10), plus 4 more in
  three other PHASE-13 scouts and the plan. These are briefs and records of finished work, and most of their line numbers
  were already stale before the regroup.
- `DESIGN-frontend-grammar.md`: the deleted JSON/XML arms (134, 1105, 3137) and a plan row (3142).
- `DESIGN-locale-facility.md`: the `computerAttributes` sink (664), which no grammar file declares any more.
- `OO_DESIGN.md:1204`, `CODE-SPEC-AUDIT.md`, `.claude/workflows/spec-grammar-impact.js` (3), `scripts/arch/r2_mechanism_cases.json`
  and two examples in `scripts/spec/audit_code_citations.py`.

That is this note's class, a line-number citation with no resolver. The shape that ends it is the one this addendum used: cite
`File.g4#rule` and let `grammar_source.parse` resolve it, with a drift test that refuses a `.g4:<digits>` citation in a
live doc.
