## Entry 4365 — 2026-12-04 14:20 PST — FUNCTION LENGTH walks the group cursor; a fill that sends a number is decided at bind (PB6723, PB6322; PB6677 discharged); PB6712: three 1985 messages cite the 1985 rule, and the run time's messages are counted; PB6723, PB6322 and PB6712 carried onto main; PB6321's MovedRecordBuilder leaves MoveEmitter; A hold is a status: `work.py check` refuses a hold written only in prose (PB6183)

### FUNCTION LENGTH walks the group cursor; a fill that sends a number is decided at bind (PB6723, PB6322; PB6677 discharged)

Wave 20262298 group A (branch `worktree-wf_ca67efa7-47d-1`). The group bundled six notes. Two landed and one was discharged.
PB6321, PB6230 and PB2622 were not done. Each has an addendum beside its note that says why.

**PB6723: one component-ordinal law.** On this tree `IntrinsicBinder.VariableLengthGroupSum` still had its own `CellOrdinal`
for a cell-backed group. It took DynBase, added the member's class ordinal minus the group's, then added a per-occurrence
shift. That is the third copy of the law that PB6314 unified. The walk now carries the group's `ViewCursor`
(`Over`, `Child`, and `Indexed` for each fixed occurrence it unrolls). A dynamic-capacity table takes its cell segment
from `StoragePath`, and a dynamic-length member takes its slot window from `ToPlace`. `CellOrdinal` is deleted, and so is
the last `WindowComposers` exemption in `WindowLevelStepDriftTests`. Probe `pb6723.cob` is an EXTERNAL record with a fixed
OCCURS 2 group, and each occurrence holds a dynamic-length item and a dynamic-capacity table. It printed LENGTH 25, 10
and 9, the hand-computed values. The emitted ordinal is now written in the shared law's expression form, so the oracle
reports C# text differences in those cases.

**PB6322: `MoveKind.FillNumber`.** A digit-only ALL literal, or a HIGH-VALUE or LOW-VALUE that the PROGRAM COLLATING
SEQUENCE makes a digit (PB5677), sends a NUMBER to a numeric or numeric-edited receiver. Until now only the emitter knew
this. It re-called `MoveClassifier.Kind` and re-derived the fill character, while `MarkFillImageStorage` had already
forced the receiver into image storage. Now one producer builds every written figurative,
`ExpressionBinder.FigurativeOperand` (INITIALIZE's VALUE senders included). It records the digit in the alphanumeric and
national sequences (`BoundFigurative.AlphanumericDigit`, `NationalDigit`). `MoveClassifier.SendsNumber` and `FillDigit`
pick the digit that matches the receiver's class (§2023:8.3.3.6.4 GR6/GR7, §2023:14.9.25.4 GR7 Table 17). `Kind` answers
`FillNumber` before the image-fill arm. The emitter takes the bound kind. Its edition test is the new register row
`DialectBehavior.FillNumberSpansReceiverDigits`, VCR 7.138, which replaces an inline `DialectLevel < 2002`; the
`InlineEditionComparisonDriftTests` entry for it is deleted. `FillNumberKindDriftTests` pins the shape.

The first version carried only the alphanumeric digit. The targeted conformance run caught the mistake:
`2002/g2mov13_figurative_category_numeric` printed `NNI=[555]` where the golden expects `[777]`. NNI is a USAGE NATIONAL
numeric-edited receiver, so it reads the national sequence. Carrying both digits and choosing by the receiver's class
fixed it. In the rerun, 3153 of 3153 passed.

**PB6677: discharged.** PB3252 slice 1 (022c58e817) already made `PicInfo.ZonedWidth` the one width read by every site.

**Self-review.** Architecture: the fill decision now lives at bind, the emitter only renders it, and one producer builds
figuratives. Code: the digit is read through the cited Table 17 class context, and the two predicates are shared by
classifier and emitter. Performance: two nullable chars per figurative, no hot-path allocation. Duplication: removed the
emit-time re-classification and the third ordinal walk.

**Targeted verdicts.**
- Unit: `Passed! - Failed: 0, Passed: 103`.
- Conformance (MOVE, figurative, national, collating, LENGTH, INITIALIZE and the PB5677, PB5176 and PB426 cases):
  `Passed! - Failed: 0, Passed: 3153`.
- RepoDrift (InlineEditionComparison, DialectBehavior, VersionChange): `Passed! - Failed: 0, Passed: 19`.
- `doc_audits.py --check`: GREEN.

### PB6712: three 1985 messages cite the 1985 rule, and the run time's messages are counted

Re-probe on this build (`run_probe.py --std 85`): all three reproduced. COBOL2318 for a switch's mnemonic-name used as a condition ended in
`ISO §2023:8.8.4.6.1; the §2023:8.8.4.6.2 format` inside its `what` words; COBOL1639 for `MOVE A TO ADDRESS OF A` said "§2023:8.9 does not
reserve the word"; the run-time `CALL "NOSUCH"` ended `(ISO §2023:14.9.4.4 GR3b — EC-PROGRAM-NOT-FOUND)`.

The first two pass `EditionCitationNet` because each line also cites a §1985 rule, so the net (which asks for "a later edition and no 1985
rule") was blind to an arm that names only 2023 beside one that cites 1985. I measured the strict form (any later-edition citation at 85 outside
an edition gate): 221 refusals, 528 lines, 415 of them COBOL0903's obsolete-element notes, the rest quoting 2023 on purpose for a function or a
construct 1985 lacks. So the strict form is not a net; the mixed arm is found by reading, and each arm this note closed is pinned by its own
refusal at 85.

Fixes, at the one place each belongs: `ConditionBinder` (the switch arm cites §1985:VI.6.3.1.4, and its alphabet-name sibling the class-condition
format §1985:VI.6.3.1.2), `UnreservedKeywordReference.Report` and its sibling `OoBinder.UnreservedPredefinedObjectRefusal` (§1985:IV.8, the list of
reserved words), and the run time's program-not-found message: the run time has no edition, so `CallEmitter.NotFoundRuleText` hands the call
site's `EditionInfo.CiteRule` to `ProgramTable.CallProgram` as `notFoundRule` (§1985:X.5.2.4 GR3 at 85, nothing emitted where the run time's own
rule stands, so emitted code at 2002 and later is unchanged).

The run-time half of the net: `RuntimeMessageEditionRatchetDriftTests` counts the runtime source lines whose string literal names a §2023
clause, per file (297 lines in 66 files, re-measured after main's PB6606 split of ActivationRelations), as a ratchet that only shrinks. Goldens: refusals `pb6712-switch-mnemonic-as-condition` (all editions,
COBOL2318) and `pb6712-address-unreserved-receiver` (85, COBOL1639); `RunTimeMessageEditionCitationTests` runs the CALL at 85 and 2023.
`pb1673-null-undeclared-at-85` follows the new words. PB6712 stays `half`: the 297 lines are the remaining sweep.

Targeted tests: Conformance `WiseOwlRefusal*`, `EditionCitationNet*`, `RunTimeMessageEditionCitation*`, `RunTimeLocateFault*` Passed 12759 of 12759;
RepoDrift `RuntimeMessageEditionRatchet*` Passed 7 of 7.

### PB6723, PB6322 and PB6712 carried onto main; PB6321's MovedRecordBuilder leaves MoveEmitter

Wave 20262314 group A finished two unlanded predecessor branches and took one step of PB6321.

**The carry.** `worktree-wf_ca67efa7-47d-1` (PB6723, PB6322; PB6677 discharged) and `worktree-wf_c55d71f4-ce3-8` (PB6712) were
cherry-picked onto main 851e7c8c91. Main's PB5900 had taken `DialectBehavior` value 81 and VCR row 7.137, so
`FillNumberSpansReceiverDigits` is 82 and row 7.138 (enum, PublicAPI, facts file, note, design doc). The PB6712 branch's train
(20261203T165926Z) went RED on the `char_call.85` characterization snapshot: an 85 CALL now passes
`notFoundRule: "§1985:X.5.2.4 GR3"`. The snapshot was regenerated and re-run without the update switch (38/38).

**What main's newer nets found in the carried work.** Unit, RepoDrift and Conformance were run whole on the merged tree:
- `InterProgramFileDifferentialTests.Call_AbsentSiblingModule_StillNotFound` compiles at 85 and asserted the 2023 EC name. It now
  asserts the 1985 rule.
- PB6606 split `ActivationRelations` on main, so the run-time §2023 ratchet was re-measured: 303 lines fell to 297, in 66 files.
- `BinderMemberReaders`: `InitializeBinder` read `DataBinder.State`. `ExpressionBinder.FigurativeOperand` is now an instance
  member that `InitializeBinder` reaches through `host.Expr`.
- `PlaceDenotedItem`: `MoveClassifier.Kind`'s slice guard asks `Place.DenotedItem`.
- `ThrowArmRatchet`: `MoveClassifier.FillNumberDigits` is the one switch that `SendsNumber` and `AllLiteralNumber` read. The `_ => throw`
  arm is gone.
- `ArchitectureEdges`:
  - The fill digit reads `LiteralEnvironment.FigurativeCharacter`, so there is no Binding.Procedure -> CodeGen.Roslyn edge.
  - The `MoveClassifier -> IntrinsicArgumentRules` pair is tolerated, and PB2405 is named as its remover.
- `BackendContract`: `FillNumberDigits` is a literal value.
- `TwoArmCiteRatchet`: PB6712's six calls name their 2002 and 2014 rules, and the baseline is now 688. The CALL not-found message at
  2002 and 2014 cites §2002:14.8.4.3 GR3 and §2014:14.9.4.3 GR3 with EC-PROGRAM-NOT-FOUND, where it cited §2023. A new theory pins
  both editions.

**PB6321, one of three target types.** `RecordValue`, `MovedRecord`, `EditedValue` and `GroupRecord` (the §2023:14.2.3 GR9 record
that a MOVE fills at the activation boundary) move to `MovedRecordBuilder`, which `CallEmitter` and `OoEmitter` call. The oracle on
that change alone: `=== ARCH-ORACLE: IDENTICAL — 24130 cases`. Rows GR-14.2.3-9 and 2002-GR-14.1.3-9 were re-sited by batch. The
`ElementaryMoveConverter` step is not done. Five 1985 code reads name `ConvertSource` or `AllLiteralNumber`, whose text differs from
the reads' pins, so moving them needs a re-read. The measurement is in `kb/Work/PB6321/2026-12-03-w20262314a-moved-record-builder.md`.
PB6230 and PB2622 were not started. Each is a design-first mechanism of its own, as their 2026-12-03 addenda record.

### A hold is a status: `work.py check` refuses a hold written only in prose (PB6183)

Wave 20262303's plan came back with one group, PB5900, for the 13th time. The owner holds PB5900 for 2014 (order of
2026-11-15), but the hold lived only in the note's title and opening line while its frontmatter said `status: open`, so
`waiting_on`, `work.py next` and the planner's `ready_notes_view` read it as ready. The fix uses the hold the register
already has, `status: owner` (or `blocked`): `register_problems` now refuses an open or half note whose unquoted title or
opening line says "NOT to be fixed now" (`work.prose_hold`), and PB5900 moves to `status: owner`. With PB5900 back at
`status: open`, `work.py check` prints one problem naming PB5900.md; at `owner` it passes and `work.py next` no longer
lists it. `test_work.py` case_25 pins both refused shapes and the two that pass.

The branch's first gate (run 000001-20261203T200632Z) was RED only on harness non-observations (NIST OBSQ4A, OBSQ5A;
RepoDrift AnalyzerBuildsOnce) on a host at 100 % load. PB6643 (DEVLOG 4331) now reads that as `NOT RUN [host-exhausted]`;
the branch is gated again in its train.

On replay (wave 20262315), PB5900 had itself landed on main (0dc5905b2a), so its `status: owner` move and addendum were dropped; the check and case_25 stand.

