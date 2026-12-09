**2026-12-08, the decision's own landing: the docs it amends (wave 20262391 group A, base bd0cfe9bd7).**

**Why this note was dispatched.** PB6918 (`wrong_answer`, MINOR) was `blocked_by: [PB6838]`, so this umbrella inherited
its harm (`work.py` `inherited_harm`) and `work.py next` listed it as actionable (35th of 35 on bd0cfe9bd7). The umbrella's
work is its ~50 packages, each under its own note; what it owned itself was the docs its "Docs amended with this note"
section names, and those had landed only in part (`docs/DESIGN.md` §1.1, with PB6848 and PB6855).

**What landed here (docs only; no code, no golden, no row).**
- `docs/DESIGN.md` §1.1: the back-end selection was stale (`--backend csharp|srm|cecil (default csharp)`, no `auto`,
  against `Backends.Default => BackendId.Auto` since PB6855); now `auto|csharp|srm|cecil`, the variable, `auto` the
  default, and what `auto` does while no family is `Lowered`. RoslynBackend is described as Lower, Print, Roslyn. The
  closing "Bonus: the back ends cross-check each other" became this note's "What is lost": the differential checks the
  printers, not the semantics.
- `docs/DESIGN.md` §18 decision 23: one emit tree, back ends as printers, `auto` the default, the interim (the CIL back
  ends still lower the bound tree until P3), "the printers cross-check each other".
- `DESIGN-binder-bound-tree.md` lines 16-20, its section 2 invariant list and its section 3.3: the owner-locked "no shared lowered IR" became
  "no shared branch-level IR", the 2026-06-08 reversal stated, and a third bullet for the emit tree below the bound tree.
- `DESIGN-backend-abstraction.md` lines 16 and 20 and its section 3.2: the "There is no emit tree" sentence deleted; the CIL lowering's
  reading of the bound tree is stated as the interim P3 retires, and `RoslynBackend` as `TreePrinterBackend` over
  `Lowerer.Lower` and `CSharpPrinter` (it is the only owner of Roslyn; C# text is also recorded by `CSharpRecorder` in
  the Lowering's unconverted families, so "the only owner of C# syntax knowledge" was no longer true).
- The restatement sweep: `ARCHITECTURE.md`, `PIPELINE_DESIGN.md` (lines 10, 14, 28: the default was still "roslyn"),
  `CONTROL_FLOW_DESIGN.md`, `PROJECT_ORG_DESIGN.md` (24, 71), `ISO2023_CONFORMANCE_PLAN.md`, `REDEFINES_DESIGN.md`,
  `REARCHITECTURE_PLAN.md`, `SURVEY-codegen-emitter.md`, `CRITIQUE-encapsulation.md` (the plan's list), and the ones it
  missed: `DOC_INDEX.md` line 15, `INTRINSICS_DESIGN.md` (31, 49), `STRING_OPS_DESIGN.md`, `DESIGN-codegen-backend.md`
  (which still said the CIL back ends were "not yet built"), and `PROMPT.md` doctrine item 3 ("There is no separate
  lowered IR").
- The sweep's evidence: `grep -rn -i -E "lowered IR|no emit tree" --include=*.md docs PROMPT.md README.md .claude/skills`
  (DEVLOG excluded) now prints only statements of the rejected branch IR (`PIPELINE_DESIGN.md` 26,
  `DESIGN-binder-bound-tree.md` 283, `OO_SLICE_BRIEFS.md` 1148) and the survey's dated quotation.
- Not changed: the archived memory `project_dual_backend_goal` (the plan's section 8 last row) is outside the repository.

**The umbrella is held, not planned.** PB6918 is now a member (`cluster: [PB6838]`, `status: blocked` on the unfiled P3
package; `kb/Work/PB6918/2026-12-08-held-on-p3.md`), so `work.py` reports this note as `cluster PB6838: 1 open member(s)`
and never plans it empty (PB6129, PB2119). PB6884 (`process_only`, no harm) still waits on this note and passes no harm.
**Status `half`:** the decision's docs landed; it lands when the plan's close-out (7-2) does.
