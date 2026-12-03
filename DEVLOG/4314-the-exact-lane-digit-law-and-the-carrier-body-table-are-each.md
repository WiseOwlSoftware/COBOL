## Entry 4314 — 2026-12-03 04:09 PST — The exact-lane digit law and the carrier-body table are each written once (kb/Work PB6307, PB6267); A program-pointer CALL reaches the outermost program; ProgramTable and PagedFile split into their engines; PB6717: the conformance relation cites its own edition's chapter; Three split branches replayed onto main, and the two train reds they carried fixed at the root (wave 20262294 group A)

### The exact-lane digit law and the carrier-body table are each written once (kb/Work PB6307, PB6267)

### PB6307: the exact-lane digit law, in the bound layer

**What was wrong.** Which exact carrier a sum, product, nested quotient or literal power takes (the Int128 lane, the 256-bit wide
form or the run-time-scaled exact form), with the scale, digit bound and precision of its value, was written twice: in the bound lane
walk (`NumericLanes.Additive`, `Product`, `Quotient`, `PowerLane`) and in the renderer (`NumericRenderer.CombineAdditive`, `Multiply`,
`Divide`, `Power`), line for line, under two names for each limit (`PicInfo.ScaledCarrierDigits` / `ReceiverContext.IntermediateDigits`,
`CobolWide.MaxDigits` / `RuntimeApi.WideMaxDigits`). Only `NumericRenderer.AssertLane`'s internal compiler error held the copies equal.
The unknown-bound alignment rule had a third spelling (`IntrinsicCarrierRules.AlignmentShiftsUnboundedOperand`) and the power lane a
second (`PowerLane` restated `NumericLanes.Power`, whose `literalOne` parameter no caller set).

**Re-probe.** Read on this tree (aade19d7fa): the four renderer arms and the four bound functions computed the same `s`, `precision`,
`digits`, `wideDigits`, `alignedBound` and `knownSumLeavesLane` values. `CombineAdditive`'s `!_rcv.Real` guard was unreachable: under
a floating-point receiver `NumericLanes.Combine` answers binary64, so the combine never reaches `CombineNative`.

**Fix.** `NumericLanes` (`Binding/Bound/NumericLanes.cs`) holds the law over a new `ExactFacts` record: `Additive`, `Product`,
`NestedQuotient`, `LiteralPower`, `AlignmentLeavesLane`, `DigitBound` and `QuotientDigitBound`. `LaneOf`'s `Binary` and `PowerLane`
read it over bound nodes; the renderer reads it over the operands it rendered (`NumericRenderer.Facts`) and only spells the C#;
`IntrinsicRenderer.RenderWide` and `ArithmeticEmitter`'s subsidiary quotient read its digit bound. The duplicate limit names, the
renderer's `DigitBound`, `QuotientDigitBound` and `Carried`, and `AlignmentShiftsUnboundedOperand` are deleted; `PowerLane` asks
`NumericLanes.Power`. `AssertLane` stays: it now checks only what is still derived twice (the lanes of leaves, function values and
powers), which kb/Work PB6308 and PB6257 own.

**Neutrality.** `python scripts/arch/compare_oracle.py --no-build`: `=== ARCH-ORACLE: IDENTICAL — 24095 cases (baseline aade19d7fa56,
new aade19d7fa56-dirty) ===`, and again after the cherry-pick onto 6481128f6b: `=== ARCH-ORACLE: IDENTICAL — 24095 cases (baseline
6481128f6bfb, new 4fef463268b7-dirty) ===`.

**Tests.** `NumericLaneDriftTests.TheRenderersExactArms_ReadTheOneDigitLaw` holds the four renderer arms to asking the law and
computing no bound of their own; `TheDigitLaw_GivesItsDocumentedAnswers` pins the law's documented cases (PB4729's 49-digit
alignment, PB1900's 42-digit product, the literal power's wide form). Targeted run: `Passed! - Failed: 0, Passed: 3301` (the unit
tests over Lane, Carrier, Wide, Quotient, Power, RuntimeApi, DocCommentShape and ThrowArmRatchet).

### PB6267: which runtime body serves a function on each carrier is one table

**What was wrong.** A function's exact-carrier bodies were spelled once per carrier, each in a switch keyed on the function:
`RenderDec`'s 38 arms (the SDIDI body, with `when num.StandardDecimal` / `when !num.StandardDecimal` guards for the per-mode bodies),
`RenderExactUnary`, `RenderWide` and `RenderWholeAligned`. The bound layer's `IntrinsicCarrierRules.NativeSdidiBodies` and its two
result sets restated `RenderDec`'s arms, and `FunctionValueLaneDriftTests` regex-parsed `RenderDec`'s text (arm heads, guards and
whether a body started `Dec(`, `Exact(` or `new NumX(`) to hold them equal; five other drift tests parsed the same switch text.

**Re-probe.** Read on this tree: the switch text, its guards and the six text-parsing tests as the note and the predecessor's report
(w20262284d) describe. The predecessor's unapplied draft (`edit5.py`) was checked arm by arm against the switch before use.

**Fix.** `CodeGen/Emit/IntrinsicCarrierBodies.cs` holds a row per catalog function and a column per exact carrier: `Sdidi` (every
mode) with `NativeSdidi` / `StandardSdidi` overrides read through `Row.SdidiFor(standard)`, `Exact`, `Wide` and `WholeAligned`. Each body
names its runtime member through its `RuntimeApi.IntrinsicBody` constant and carries its intake (`SdidiIntake`, 16 cases) and its result
(`SdidiResult`) or shape (`ExactShape`, `WideShape`). The renderer keeps one arm per intake or shape: `RenderDec` returns
`Sdidi(ic, body)`, and `RenderExactUnary`, `RenderWide` and `RenderWholeAligned` read the row. The drift tests read the rows; the two that
pair a body with its argument intake (`IntrinsicCarrierAgreementDriftTests`, `IntrinsicModeFlagCoverageDriftTests`) pair each SDIDI body
with the renderer's arm for its intake. The binary64 column (`Binary64Bodies` and its refinements) and the scaled Int128 switch stay as
they were, recorded on the note; the routing sets are kb/Work PB6257's. `ThrowArmRatchetDriftTests` pins IntrinsicRenderer.cs at 4: the
four enum switches over the table's intakes and shapes end in an `UnreachableException` arm (CS8524).

**Neutrality.** `=== ARCH-ORACLE: IDENTICAL — 24095 cases (baseline 6481128f6bfb, new 4fef463268b7-dirty) ===`.

**Tests.** Unit filter over Carrier, Exact, Float, FunctionDevice, FunctionValueLane, Intrinsic, OperandStringChannel, ReceiverShape,
RuntimeApi, ThrowArmRatchet, WholeRange, Wide, Lane, DocCommentShape, Quotient, Power, DecimalPointMode:
`Passed! - Failed: 0, Passed: 26718, Skipped: 0, Total: 26718`.

### A program-pointer CALL reaches the outermost program; ProgramTable and PagedFile split into their engines

Wave 20262252 group B (kb/Work PB6608, PB6607, PB6609, PB6611), one root each in the run-unit program table and the keyed
store's page layer.

**PB6608, the defect.** A CALL through a program-pointer resolved the held name through the activator's scope. Re-probed on
the base: in a program that contains a `PTRWORK` while an outermost `PTRWORK` follows, `SET P TO ENTRY "PTRWORK"` then
`CALL P` printed `CONTAINED PTRWORK`. ISO §2023:13.18.60.4 GR24 ("For a COBOL program, the address is for an outermost
program") and §2023:8.4.3.13.4 GR2 make the pointer's content an outermost program, and §2023:14.9.4.4 GR3 makes it "the
location of the program being called", so the scope rules of §2023:8.4.6.3 (SR1, a contained program visible in its container)
have no say. The fix is at the one place: `ProgramTable.Activate` takes a SCOPE path, null locating an outermost unit alone
(the host boundary's resolution), and both pointer entries pass null. The function-pointer arm is fixed the same way.
Goldens `14.9.4-CALL/pb6608_pointer_call_outermost` (2002) and its refusal at 85; the two rows the defect sat under stay
CONFORMS and gain the witnesses (batch `w20262252b-pb6608-pointer-call-outermost`, GAP 0 → 0). The runtime's
"§2023:8.4.6.3 rule 4" labels became SR3.

**PB6611, one flush.** `StatementLanding.Flush` is the one loop that flushes a statement's edited trees and sets their meta
roots; `StatementLanding.Complete`, the retirement (and the COMMIT's reversal) and `KeyedStore.RollBack` call it, and
`PagedFile.FlushRestored` is gone. `TreeChange` is the one edited-tree shape (`IRestoringTrees.Edited` returns it, its own
`PrimeRoot` constant deleted) and `PageStatement.SetRoot` the one reader of the root code. `KeyedStore.RollBack` keeps its own
begin and completion: it answers '30' for a refused flush where `Complete` answers the completion's status.

**PB6609, PagedFile.** The store keeps its state and the changing statement (`Begin`, `Complete`, `Reserve`) and owns four
engines: `PageIo` (medium, cache, counters, every refusal), `StoreMints`, `StorePromotion` (the coherent entry and the restart
rule, promotion and retirement, CHECKPOINT, CLOSE, COMMIT, the UNACKNOWLEDGED rollback) and `StoreOpening` (creation with its
undo, OPEN with the adoption rule and the fence). The ten small types of the old file each have their own. PagedFile's public
operations stay the callers' entries.

**PB6607, ProgramTable.** `ProgramCatalog` (registration and lookups), `ProgramNode`, `SiblingModuleProbe` (the one reader of
the dynamic-probe switch and the one reflection), `ActivationConformance` (GR3d's admission and GR9/GR10's landing) and
`CodeLoadFaults` leave it: 1,203 lines to 849.

**What could not move, and why.** About thirty stored 1985 code reads name `ProgramTable.cs#Activate`, `#CancelNode`,
`#RunModule` and their siblings, and one names `PagedFile.cs#Reserve`; `code_read_landing.py` refuses a landing that moves a
member a read names until the read is redone. So the activation boundary, CANCEL and the run-unit entries stay in
ProgramTable, and the reservation in PagedFile; the remaining extraction is a lead paired with that re-read. The check on this
branch: "no stored code read names code this change moves".

**Self-review.** Architecture: each new type is one engine with its state; the facades keep the shipped and caller-facing
entries. Full code: Create and Open count the same reads (the three meta pages through `PageIo.TryReadRaw`), the mints keep
their order of updates, `StorePromotion` is the old code with its fields. Duplication: the three probe-then-lookup repeats are
one; the two prime-root constants and the two flush loops are one. Performance: no new allocation on a hot path (the engines
are made once per store or run unit).

**Tests.** Unit, the programs/CALL/CANCEL/probe/registry/run-unit/host/store/keyed/commit/rollback/drift population: 32893/32893
passed. Conformance, the NIST IC/IX/RL programs and the call, cancel, pointer, commit, rollback, indexed, relative, program
and module cases with the two new ones: 4027/4027. RepoDrift: 269/269 (after the re-sites of the moved members'
code-locations: `ActivationConformance.cs#LandArguments`, `ProgramCatalog.cs#OutermostName`, `PageIo.cs#TryWrite`). The
DESIGN-architecture-review §4 oracle against the base: `=== ARCH-ORACLE: DIFFERENT — 2 of 24064 cases differ` — the two
ADDED cases are this landing's goldens; every existing case's C# and diagnostics are identical. The Linux gate (WSL, HEAD
da97d9f08): unit 43716/43716 and conformance 29943/29943 GREEN; its one red is the `selftests` leg's
`scripts/hooks/test_forbidden_commands.py` (398/400, the two `[unit] git push https://github.com/WiseOwlSoftware/COBOL` cases),
a script this landing does not touch, reported as a lead.

### PB6717: the conformance relation cites its own edition's chapter

**Re-probe.** `conformance-suite/cases/14.9.23-INVOKE/oo-interface-arg-mismatch.cob` at `--std 2002` (a PIC 9(6) argument against a PIC 9(4) BY REFERENCE formal) reported COBOL0828 with `(ISO §2023:14.8.2.3.2 rule 2)` and the clause list "ALIGN, BLANK WHEN ZERO, DYNAMIC LENGTH, JUSTIFIED, PICTURE, SIGN and USAGE", though §2002:14.7.1.2.1 lists "BLANK WHEN ZERO, JUSTIFIED, PICTURE, USAGE, and SIGN". The note's lead reproduced.

**Fix shape.** One table, `ConformanceClauses` (Runtime), holds the conformance-for-parameters chapter's designators per edition (§2002:14.7.1 and 14.7.2, §2014:14.8.1 and 14.8.2, §2023:14.8.2 and 14.8.3) and the clause list rule 2 compares; each clause was checked with `cite.py --check` against its edition's text. The relation's public entries (`ParameterViolation`, `CallArgumentViolation`, `ActiveClassFormalViolation`, `CallReturningViolation`, `ReturningViolation`) take the table; null is the run time's, which has no edition and cites §2023 as `ObjectReferenceSet.Rules2023` does for SET. The compiler's callers pass `OoConformance.ParameterClauses(edition)`; the emitted universal case passes `ConformanceClauses.For(year)`; `NameBoundParameterViolation`, the relation only COBOL-2002 asks, is §2002's by definition. The sibling arms (group rule 1, strong type, object reference, pointer, rule 2 identity, "Additionally" b) to e), BY CONTENT, the returning pair) all read the table.

**Not changed.** Secondary cross-references inside the reasons (§2023:8.5.3.1, 8.5.1.12, 14.9.25.3, 14.9.39.3, 8.8.1.1, the returning pair's SET rules) and the 2014 MATCH reason (`ActivationMatch`, "§2023:9.3.6 match rule 3 e)") still print 2023 numbers below 2023.

**Tests.** `ConformanceClausesEditionTests` (8 tests): each arm at each edition cites its own designator and no other edition's; the table's numbers; the name-bound relation is §2002's; the compile of the INVOKE negative at 2002 prints `§2002:14.7.1.2.1 rule 2` and no DYNAMIC LENGTH; a source scan that every compiler-side call passes its clauses. 221 related unit tests pass; the two universal-INVOKE goldens (pb5686 at 2002, pb480 at 2023) still match their `.out`. No golden was added: the verdict is unchanged and `conformance-suite/wiseowl/diagnostics/oo-interface-arg-mismatch.json` already pins refusal at 2002, 2014 and 2023.

### Three split branches replayed onto main, and the two train reds they carried fixed at the root (wave 20262294 group A)

Wave 20262294 group A finished three predecessor branches. Each of them had returned SPLIT and none had landed: w20262288a (kb/Work PB6307, PB6267, and the PB6308 addendum), w20262252b (PB6608, PB6607, PB6609, PB6611) and w20262288b (PB6717). Their pending entries beside this one describe each mechanism. All 13 commits were cherry-picked onto main faeccf3c04, and this entry records only what the replay and the two train reds needed.

**Replay conflicts.** `ProgramTable.Activate` took the PB6607 extraction (`ActivationConformance.Admit`). Main had since split ActivationRelations (PB6606), so the comments of the moved block now name `ArgumentConformance` and `ReturningConformance`. The two inventory rows that cite `LandArguments` (2002-GR-14.1.3-9 and GR-14.2.3-9) kept main's witnesses, moved the site to `ActivationConformance.cs#LandArguments` and added the retired-witness line. In DESIGN-architecture-review §8.3 the PB6606 row and the two PB6607 and PB6609 rows were all kept. The citation baseline was regenerated (1819 entries).

**Train 20261203T104514Z red (PB6267).** `RuntimeApiGuardTests` failed with "IntrinsicRenderer.cs: 1 bare Cobol*. access". PB6307 had deleted `RuntimeApi.WideMaxDigits` once the arithmetic lanes moved to `NumericLanes`. PB6267 then wrote `CobolWide.MaxDigits` bare in the wide column's bound. The façade constant is back, and the renderer asks it.

**Train 20261203T101247Z red (PB6717).** There were two failures. `ConformanceClauses.For(int year)` wrote two edition edges inline, which `InlineEditionComparisonDriftTests` refuses (kb/Work PB6031). The choice now goes through `EditionInfo.Choose<T>`, the generic form of `Cite`'s one edition choice; `Cite` calls it, so the edges stay written once. The chooser, `ConformanceChapter.Of`, sits in the binding model, because the code generator may not read `compiler.binding`: `ArchitectureEdgesDriftTests` refused a first draft that left it in OoConformance. The emitted universal INVOKE names the chosen table by its `Field` (`ConformanceClauses.Iso2002`), so no edition year reaches the generated code. `OoConformance.ParameterClauses` is deleted. The second failure was the `pb3127-nested-any-length-clause-differs` refusal, which expected the 2023 designator at 2002 and 2014. It now expects the reason text common to all three editions. `ConformanceClausesEditionTests` pins the designator for each edition, and its `Field` assertion pins the emitted name.

**Left open.** PB6308 and PB6257 are left open. The addendum `kb/Work/PB6308/2026-12-03-the-two-walks-differ-in-kind.md` lists six differences in kind between the two carrier walks, each needing a decision before a fold. PB5580, multiple CLASS inheritance at 2002, is a multi-slice facility (its 2026-11-15 design addendum) and was not started.

**Verdicts.** Build 0 warnings, 0 errors. Characterization `Passed! - Failed: 0, Passed: 38`. RepoDrift `Passed! - Failed: 0, Passed: 273`. Unit `Passed! - Failed: 0, Passed: 44125`. Conformance (CALL, INVOKE, universal, oo-, pb3127, pb6608, pb5686, pb480, pb1164, IX/RL) `Passed! - Failed: 0, Passed: 1616`.

