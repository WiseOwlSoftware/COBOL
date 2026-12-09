## Entry 4534 — 2026-12-08 13:21 PST — PB6838: the emit-tree decision's docs land, and the umbrella stops being planned as one group

**Why this group existed.** Wave 20262391 dispatched PB6838, the umbrella decision of the emit-tree migration (one emit
tree, two printers; about 50 packages), as a single fix-lane group. Re-probe on bd0cfe9bd7: `work.py next` listed it 35th
of 35 actionable, with no harm of its own; it inherited `wrong_answer` from PB6918, which was `blocked_by: [PB6838]`
(`inherited_harm`). PB6918 really waits on the plan's P3 (the first IL printer), which has no note yet: no code under the
three CIL back-end projects reads `EmitModule` or `ConversionKind`.

**What the umbrella still owed itself** was its "Docs amended with this note": only `docs/DESIGN.md` §1.1 had been
amended (PB6848, PB6855). Landed here, docs only:
- `docs/DESIGN.md` §1.1: the back-end selection still said `--backend csharp|srm|cecil (default csharp)`, though
  `Backends.Default` has been `BackendId.Auto` since PB6855; now `auto|csharp|srm|cecil`, `WISEOWL_COBOL_BACKEND`, `auto` the
  default and what it does with no family `Lowered`. The closing "the back ends can cross-check each other" became the
  note's "What is lost": the C#-against-IL differential checks the printers, not the semantics.
- `docs/DESIGN.md` §18 decision 23, `DESIGN-binder-bound-tree.md` (lines 16-20, its sections 2 and 3.3, where a third bullet now
  states the emit tree below the bound tree), `DESIGN-backend-abstraction.md` (lines 16 and 20, its section 3.2: "There is no emit
  tree" deleted, the CIL lowering's reading of the bound tree stated as the interim P3 retires, `RoslynBackend` as
  Lower, Print, Roslyn).
- The plan's section 8 sweep (`ARCHITECTURE.md`, `PIPELINE_DESIGN.md`, `CONTROL_FLOW_DESIGN.md`, `PROJECT_ORG_DESIGN.md`,
  `ISO2023_CONFORMANCE_PLAN.md`, `REDEFINES_DESIGN.md`, `REARCHITECTURE_PLAN.md`, `SURVEY-codegen-emitter.md`,
  `CRITIQUE-encapsulation.md`) and the restatements its list missed: `DOC_INDEX.md`, `INTRINSICS_DESIGN.md`,
  `STRING_OPS_DESIGN.md`, `DESIGN-codegen-backend.md` (which still called the CIL back ends "not yet built") and
  `PROMPT.md` doctrine item 3. After it, `grep -rn -i -E "lowered IR|no emit tree"` over the docs, `PROMPT.md`,
  `README.md` and the skills prints only statements of the rejected branch IR and one dated survey quotation.

**The register.** PB6918 joins the campaign (`cluster: [PB6838]`, `status: blocked` on the unfiled P3 package,
`blocked_by: []`; addendum `kb/Work/PB6918/2026-12-08-held-on-p3.md`), so `work.py` reports PB6838 as `waits on cluster
PB6838: 1 open member(s)` and no longer plans it. PB6838 is `half` (its docs landed; it lands with the plan's close-out),
`closes_rows: []` with its reason unchanged; addendum `kb/Work/PB6838/2026-12-08-docs-landed-umbrella-held.md`. No code,
golden, inventory row or diagnostic code changed; COBOL9218-COBOL9220 are returned unused.

