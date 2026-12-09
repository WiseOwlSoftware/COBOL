## Entry 4576 — 2026-12-09 08:36 PST — Waves 20262246 B and 20262381 A: two Table-16 and ref-mod defects, the sole-operand home, one LENGTH fold, the procedure-range rules, one tail for the phrase-bearing intrinsics; PB5580: a class of several superclasses may derive from any class of its lineage

### Waves 20262246 B and 20262381 A: two Table-16 and ref-mod defects, the sole-operand home, one LENGTH fold, the procedure-range rules, one tail for the phrase-bearing intrinsics

Wave 20262246 group B (PB1754 campaign lane) took the intrinsic-binder group: PB6331, PB6375, PB6376, PB6377, PB6380, PB6381,
PB6391, PB6392, PB6393, PB6423 and PB6538. The predecessor (w20262225g) had stopped at its first step, so the work started
fresh on main 6b9d926a63. Nine notes landed or were discharged. PB6375 was built but held, because it owes 1985 code
re-reads. PB6380 (the generic intrinsic tail) landed with wave 20262381 group A, below.

**PB6376 (defect).** Re-probe: a FUNCTION-ID returning an alphanumeric 01 group, `MOVE FUNCTION GRPF () (2:3) TO X`, was
COBOL1629, because ResultRefMod read the category from `Item.Pic` and a group has no picture. ResultRefMod now asks the one
operand-category reader. A strongly-typed group stays refused, since its class is its type-name (§2023:8.5.2.1). Once SR2
admitted the group, the build emitted `CobolString.RefMod(<record struct>, …)` (CS1503), so the result is now sliced
through `RefModBinder.RefModView`, the view builder a data reference uses. The alphanumeric group returns "BCD" and the
national group "CDE". Goldens: `pb6376_function_group_result_ref_mod` (accepted at 2002) and
`pb6376-function-strong-group-result-ref-mod` (COBOL1629).

**PB6377 (defect).** Re-probe: `MOVE FUNCTION HIGHEST-ALGEBRAIC (E) TO X`, with E PIC ZZ9, compiled and displayed 999.
MoveTable16 read the folded literal by its text. A folded function value now takes its row from IsIntegerOperand, which
reads the function's §2023:15.2 type. Table16Framing asks NumericFunctionResult, so a folded call and an unfolded call get
the same Table-16 row and the same `--permissive` framing. The MOVE is now COBOL0819. Goldens:
`pb6377_move_folded_integer_function_to_alphanumeric` (accepted, "999") and `pb6377-move-folded-numeric-function-to-alphanumeric`.

**PB6331.** Every caller now reads `SoleOperand` directly. Deleted: ConditionBinder's SoleDataRef, SoleDataReference and
SolePrimary forwarders, IntrinsicBinder's and CompileTimeExpressionEvaluator's forwarders, and the seventh copy, the
tier-by-tier walk in SearchAllFormat2Rules. That walk agreed with the descent on every tree: the arithmetic tiers are
`X ( op X )*` over `addOp unaryExpression | primaryExpression`. These moved to SoleOperand: SoleFunctionCall,
SoleOoIdentifier, SolePredefinedObject and SoleNumLiteral. ReduceArgument, ArgumentOperand and UnwrapBareBool moved to the
Frontend as `ActivationArguments`. Four drift tests were re-pointed, and seven inventory code-locations were re-sited.

**PB6538: discharged.** The relational-operator fold had already landed as PB6334 (9fcbfa2ccd, `RelationalOperators.Of`).

**PB6423.** `EditionInfo.ReservedWordProhibitionRule` is now the one citation of the prohibition (§2023:8.3.2.1 SR1).
Both the COBOL0901 sentence and its Citation field use it.

**PB6381.** `BindByteLengthFold` is gone. `BindLengthFold(sig, args, bytes)` is the one fold, and its arms check the unit
only where the count differs. Two things stay per-function: whether a literal is admitted, and the wording of the refusals.
The messages are byte-identical.

**PB6391 and PB6393.** `Validation/ProcedureRangeRules` now holds the procedure-region rules that VersionConformancePass had
grown. VersionConformancePass builds it once per group and calls it at the same point in its walk, so the diagnostic order
cannot change. `Binding/Procedure/SortMergeProcedureRanges.Of` is the one per-statement reader of a SORT or MERGE's
procedures, and it includes a refused statement's resolved procedures. ProcedureReach and all three rules read it. Each
program's procedures and closures are now built once. The one behaviour change is the disagreement PB6393 reported: a MERGE
in a refused SORT's resolved input procedure is now COBOL1572 at 2023. Golden:
`pb6393-merge-in-refused-sort-input-procedure`. DESIGN-architecture-review §8.3 (6) was amended, and the inline-comparison ratchet
(6→5) was lowered. The two-arm-cite ratchet (681→680 on the replayed tree) fell with PB6423, whose report no longer cites §2023:8.9.

**PB6392.** `LevelNumberCst.Value` is the one level-number reader; `088` reads as 88. It replaced about thirty token-text
parses, including the six CA1806 discards. `InGatedDataEntry` now compares the value. A new drift test,
`LevelNumberReaderDriftTests`, refuses `levelNumber().GetText()` anywhere under `src/`.

**PB6375: built, then held.** `Binding/OperandClass` was built as the operand-classification law (commit f4d12b1b5e):
Table-2 class, category and integer, moved unchanged out of the intrinsic types with every caller re-pointed. Its targeted
tests were green and its oracle run was identical apart from the ADDED goldens. `gate.py --audits-only` was then RED on
CODE READ LANDING: 23 stored COBOL-85 code reads name a moved member, and each would be owed a re-read. Those re-reads belong
to the 1985 lane, so the commit was reverted (dfd44fa044). The note stays open with an addendum telling the next owner how
to cherry-pick it.

**Oracle.** On 5c7fd5b491 (everything above except PB6375), `compare_oracle.py` printed
`=== ARCH-ORACLE: DIFFERENT — 9 of 24071 cases differ`. All 9 are the ADDED goldens of this change, and every existing case
is identical. On f4d12b1b5e (with the since-reverted PB6375) the verdict was the same.

**Self-review.** One mechanism per job: each moved member has one home and no forwarder. No year comparison was moved into
a new type. The per-program caches are reference-keyed and built on demand, and the run-time paths gained no allocations.
Targeted tests and their verdict lines are in the group's report.

**Wave 20262381 group A: the replay, the train's two reds, PB6380, PB6581.** Group B's branch was gated in train
20261201T122519Z, which went RED and bisected to it. Two of its reds were the branch's: `EditionGateArmDriftTests` read
only VersionConformancePass as the bound arm, so `MergeInSortMergeProcRemoved2023`, whose gate PB6391 moved into
ProcedureRangeRules, looked orphaned; and `name-comparisons.json` still named `VersionConformancePass.CalledFromRange`. The
other four were host timeouts (MessagingPeerTests, ProcessObservationDriftTests, AnalyzerBuildsOnceDriftTests). Group A
replayed the branch's commits onto main 6df66cac2e by cherry-pick (the PB6375 commit and its revert were left out as a
net-empty pair). Thirteen files conflicted where main had reshaped `ConditionBinder.ReduceArgument` around the one
`expressionArgument` brace (kb/Work PB6437); the moved reduction gained that overload as `ActivationArguments.Reduce`. The
four conflicted inventory rows were re-sited by replaying the group's own record_verdicts records. The drift test now reads
ProcedureRangeRules as bound arm (and lost a duplicated dictionary key), the name-comparison site was re-pointed, and the
two ratchets were measured on the merged tree.

**PB6380.** The phrase-bearing intrinsics (STANDARD-COMPARE, the LOCALE functions, the case functions' LOCALE phrase, TRIM,
FIND-STRING, SUBSTITUTE, CONVERT, MODULE-NAME, NUMVAL-C / TEST-NUMVAL-C and the EXCEPTION-FILE file argument) each built
their own node after their own copy of the §2023:15.3 screen. Each now ends in `PhraseCall`, the one tail: the class screen,
the arm's rules that read the screened operands, the §15.x.1 result type and the node, with the phrase facts added through
`with`. One row-arity screen, `RowArityRefused`, serves the generic path, STANDARD-COMPARE (which had hand-written the row's
2..4) and the LOCALE functions. LENGTH and BYTE-LENGTH fold and build no call, so they screen directly. Two drift tests pin
the shape. `compare_oracle.py --base 0fdfa18784` printed `=== ARCH-ORACLE: IDENTICAL — 24453 cases`.

**PB6581.** It is measured, not fixed: the ten latest matrix merge groups took 10.1 to 15.9 min. The eight Windows shards
set the wall, each paying a 192 s build before about 6 min of tests. The addendum names the next step: build the Windows
leg once.

### PB5580: a class of several superclasses may derive from any class of its lineage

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

