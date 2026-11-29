## Entry 4143 — 2026-11-29 11:53 PST — The SymbolTable decomposition is designed: DESIGN-architecture-review §8.3 (10), thirteen steps (kb/Work PB6476)

`SymbolTable` is one partial class of 5,927 lines in the 36 files of `src/WiseOwl.Cobol.Compiler/Binding/SymbolTable/`
(`wc -l` at main 94837ef50e). Listing step 6b gathered every name table into it after R1 was approved, so §8.3 had no entry
for it, and the R2 review filed it as PB6258, PB6291, PB6274, PB6275, PB6278 and PB6368. This change is the design only: no
file under `src/` or `tests/` changed.

**What the design decides** (the reasons are in PB6476):
- The ownership unit of `NameTableOwnershipDriftTests` rules (1), (2) and (5) becomes a namespace. Scoped to the type, the rule
  that keeps names in one place is what makes the type grow.
- The namespace is `WiseOwl.Cobol.Compiler.Binding.NameTables`, folder `Binding/NameTables/`; the type keeps the name
  `SymbolTable`. This is PB6368's naming decision: a namespace `Binding.SymbolTable` hides the type (CS0118), and `Symbols` is
  the snapshot layer's segment.
- Every nested type becomes a top-level type of the namespace, and the per-element store is split into one table type per name
  class over `ElementEntries`. `SymbolTable` keeps the composition, the recording funnel and the sweeps over several tables.
- Typed identification (PB6274) is a `NameClassOf<T>` token and `Identify<T>` answering `IdentifiedName<T>`, not a union: a
  union would still be one answer type every caller switches over, and unions are not adopted here (PB6168). The
  procedure-name's answer, the one sum, is a `closed` record.
- The REPOSITORY prototype resolution and its diagnostics move to `RepositoryPrototypeBinder`: the store answers, a pass reports.
- PB6278 had already landed (wave 20262194), so it is not a step; step 13 keeps its one enumeration as `NameSet`'s rows.

**The order:** PB6258 (the namespace), PB6291 (`ObjectClassNames`, `RepositoryScope`, `NameKeys`), PB6274 (typed
identification), PB6275 (`TieredNames<T>`), then the new notes PB6477 to PB6485: the rest of the group tier, the tableless
comparisons, the prototype binder, `ElementEntries` with the leaf tables, the procedure, prototype and file tables, the report
and constant tables, the type, index and CAPACITY tables, the data-name and condition-name tables, and the name set with
`Declarations`. Each step is one wave proven by `compare_oracle.py` IDENTICAL, and each names its pinning test; three drift
tests are new (`NameTableCompositionDriftTests`, a ratchet that reaches zero at step 13; `IdentificationAnswerDriftTests`;
`NameTablesReportNothingDriftTests`).

**Also changed:** §8.1 row 7 no longer lists the symbol table under `compiler.model` (it moved to `compiler.binding` with
listing step 6b) and row 9 names it; §8.5 says why an identification's answer is typed by its request and not by a hierarchy;
`DESIGN-listing.md` section 6.7.1 points at the design.

**The order is in the notes:** `blocked_by` reads PB6258 on PB6291, PB6291 on PB6274, PB6274 on PB6275 and PB6258 on PB6368
(step 1 closes it), and PB6477 names all four earlier steps; each existing note also has a dated file beside it
(`kb/Work/<id>/2026-11-29-design-steps.md`). Ten fix-lane branches live today touch these files and land before any step starts.

**After an adversarial review of the design (2026-11-29), six corrections:**
- Rule (2)'s lookup half becomes a call-site rule at step 1. The declaration rule skips only effectively-private members, so
  every lifted table would turn it red; and exempting the namespace's declarations alone would let outside code holding a
  `CobolName` from `WordOf` call a table's lookup past the recording funnel and lose the reference from the listing.
- Step 7 now moves EVERY report out of the namespace: `ClassNames.Resolve`, the sum-counter ambiguity and the constant cycle
  join the prototype resolution, and `NameTablesReportNothingDriftTests` has no classification file.
- The §2023:11.7.4 GR5 hide crosses classes, so step 4 gives it an owner, `MethodTier` with `MethodTiers.Declares`, and the pin
  is worded around that owner.
- PB6368 is blocked by PB6258, so it cannot be dispatched alone.
- The text that said three notes had an empty `blocked_by` is reworded to the current state.
- Step 1's pin asserts that every type name of `NameTableShape` resolves, and its sites list the two classification files.

**Checks:** `work.py check`, `audit_code_citations.py --check`, `audit_doc_citations.py --check`, `doc_audits.py --check`,
`line_endings.py --check` and `rename_retired_names.py --check`, each run at this commit's tree (verdicts in the commit message).

