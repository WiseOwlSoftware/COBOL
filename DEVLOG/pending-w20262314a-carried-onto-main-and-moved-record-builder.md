## PB6723, PB6322 and PB6712 carried onto main; PB6321's MovedRecordBuilder leaves MoveEmitter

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
