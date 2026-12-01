## Wave 20262246 group B: two Table-16 and ref-mod defects, the sole-operand and operand-class homes, one LENGTH fold, the procedure-range rules

Wave 20262246 group B (PB1754 campaign lane) took the intrinsic-binder group: PB6331, PB6375, PB6376, PB6377, PB6380, PB6381,
PB6391, PB6392, PB6393, PB6423 and PB6538. The predecessor (w20262225g) had stopped at its first step, so the work started
fresh on main 6b9d926a63. Nine notes landed or were discharged. PB6375 was built but held, because it owes 1985 code
re-reads. PB6380 (the generic intrinsic tail) is open for a successor.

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
(6→5) and the two-arm-cite ratchet (663→662) were lowered.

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
