## PB5580: a class of several superclasses may derive from any class of its lineage

Wave 20262419 group A finished the open half of PB5580 as far as the copy model reaches, on top of the PB6331 group
(worktree-wf_4bbfdd19-d75-1, merged here; its own entry is `pending-w20262381a-intrinsic-binder-group.md`).

**The merge.** Main had moved code the PB6331 branch edited. The report-group helpers had moved to
`ReportSection/ReportGroupRules.cs` (PB6669), so they now use the one level-number reader `LevelNumberCst.Value` (PB6331).
The constant-length comment had moved to `ConstantLengthOperand.cs` (PB6446) and now names `BindLengthFold` (PB6381). The
extracted `ProcedureRangeRules` takes main's `DiagnosticSeverity` (PB6421). Three inventory rows keep main's new fields and
the branch's retired-witness notes. Build 0/0.

**Re-probe.** The wiseowl case `pb5580-inherited-copy-unavailable` still printed COBOL8989 at `--std 2002`. P58UC INHERITS
FROM P58UA P58UB, with lineage P58UC P58UA P58UZ P58UB BASE: BASE comes only through P58UB, whose own lineage puts P58UZ
after P58UB. This is legal source (§2002:11.2.3 GR2).

**The root.** `OoClassTableBuilder.ChooseEmittedBase` looked for the emitted base among the superclasses only. The copy model
does not need that: the copies stack above the base in lineage order, whichever class of the lineage the base is. Every
class of the lineage is now a candidate. The superclasses come first, in the order written, so every shape that built before
emits as before; then the other ancestors, in lineage order. BASE's lineage is BASE alone, so COBOL8989 now needs an
imported class (two imported classes on two lineages). That shape stays refused by the 2026-12-05 decision, and row
2002-GR-11.2.3-2 stays PARTIAL for it alone (addendum `kb/Work/PB5580/2026-12-09-addendum-emitted-base-an-ancestor.md`).

**What the new shape exposed, each fixed at its root.**
- A copy implemented its class's interfaces on its own type. Now a copy's ancestor can be a copy stacked above it, and
  that is CS0535. `OoClassSymbol.CopiesImplementedAt` puts the interfaces on the highest copy of its lineage.
- `BackendAnswers` described only the methods with no OVERRIDE clause. A copy of an override can render a fresh slot that
  has a universal dispatch case, so every method is now described.
- The repository: the reader refuses an emitted base only on a class of fewer than two superclasses. The importer resolves
  the base on the completed lineage, and reports COBOL5965 when the base names no class of it.

**Goldens.** `pb5580_base_through_an_ancestor` (2002) runs. Its 85 twin is refused COBOL0900. The wiseowl COBOL8989 case is
deleted, since its shape now compiles. `ExternalRepositoryClassImportTests` gains two tests. In the first, an importer
derives from such a class, and `P5582C OF SUPER` reaches a copy's body. The second covers two imported classes on two
lineages: COBOL8989, at the INHERITS clause, which carries the position check of the deleted `OoClassTablePositionTests` row.

**Rows.** Batch `w20262419a-pb5580-emitted-base-ancestor` restates 2002-GR-11.2.3-2 (PARTIAL; +4 test-ref, +3
code-location; GAP 2558 → 2558).

**Tests.** The targeted runs are recorded in the report `w20262419a-PB5580-report.md`.
