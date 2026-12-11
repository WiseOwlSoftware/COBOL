## Entry 4666 — 2026-12-11 04:04 PST — PB5922: COBOL1688 and COBOL1627 cite the rule of the edition in force at 2002 and 2014; PB6894: the debugging re-identification, the overlap prefill and GR9's element moves as emit-tree nodes

### PB5922: COBOL1688 and COBOL1627 cite the rule of the edition in force at 2002 and 2014

Two messages printed a later edition's citation inside an otherwise correct message.

**COBOL1688 (BY CONTENT, rule 2 d, "the same as for a MOVE statement").** `ActivationClauses.MoveViolation` wrote
`§2023:14.9.25.3 SR1`, `SR2 / §2023:8.5.3.3` and `SR9` literally and passed `MoveCitations.Iso2023` and `ConformanceClauses.Iso2023`
to the Table 16 and variable-length helpers, so a 2002 or 2014 refusal named the 2023 MOVE rules. Re-probe on the base tree: a POINTER passed
BY CONTENT to a PIC X(8) formal of a prototype refused at `--std 2002` with `(ISO §2023:14.9.25.3 SR1) (ISO §2002:14.7.1.2.2 rule 2 d) ...`.
Fix at the one table the conformance reasons already cite from: `ConformanceClauses` gains `Move` (a `MoveCitations`), `MoveClass`,
`MoveStrongType` and `MoveVariableLength` for each edition, and `MoveCitations` gains `Iso2002` (§2002:14.8.24.2, Table 17 inside SR8) and
`Iso2014` (§2014:14.9.24.2, SR10 and Table 17); `MoveViolation` takes the edition's table. The run-time verdict-only asker
(`ActivationMatch.ReturningMatches`) passes `Iso2023`, which shows nothing. `MoveTable16.CitationsOf` returns the same
edition table from COBOL-2002 on, so the MOVE statement's own refusals (COBOL0819 and the INVOKE twin COBOL0828) cite §2002:14.8.24.2 and
§2014:14.9.24.2 too: one table, no second copy. A variable-length group has no COBOL-2002 rule, so a 2002 reason cites the edition that
introduced it (§2014:8.5.1.9, §2014:14.9.24.2 SR9), the design `ConformanceClauses` already states; it is left as it was.

**COBOL1627 (an integer or numeric function where an unsigned integer is required).** `IntrinsicArgumentRules.UnsignedIntegerViolation`
wrote `ISO §2023:8.4.3.2.3 SR11` / `SR12` literally. It now takes the edition and cites `IntrinsicCitations.NumericFunctionAsInteger` (existing:
§2002:8.4.2.2.2 SR9, §2014:8.4.2.2.2 SR11) and the new `IntrinsicCitations.IntegerFunctionAsUnsigned` (§2002:8.4.2.2.2 SR10, §2014:8.4.2.2.2 SR12;
COBOL-85 states no such rule, so it names the 2023 rule with the edition gate's phrase). Its three callers pass `ctx.Edition.Edition`.

**Sweep.** A scan of every refusal golden of COBOL1688 and COBOL1627 (201 and 38 files) compiled at 2002 and 2014: after the fix the only later-edition
citation left in either message is the variable-length-group rule above. `FunctionUsageReason` (STRING and INSPECT, not COBOL1627) still writes
§2023:15.2; it is another descriptor's message.

**Goldens.** `pb5922-call-content-pointer-move-rule-2002` / `-2014` (COBOL1688, expect `§2002:14.8.24.2 SR1` / `§2014:14.9.24.2 SR1`) and
`pb5922-concat-integer-function-unsigned-2002` / `-2014` (COBOL1627, expect `§2002:8.4.2.2.2 SR10` / `§2014:8.4.2.2.2 SR12`), each refused
at its own edition; every locator passed `cite.py --check`. Three older refusal goldens (`pb3101-content-space-into-boolean`,
`pb3101-content-zero-into-alphabetic`, `pb3605-content-space-into-numeric-edited`) expected the `(ISO §2023:14.9.25.3 SRn)` tail at 2002 and 2014; their
`expect` now stops before it, and `ConformanceClausesEditionTests` pins every designator per edition (`TheTable_NumbersTheMoveRulesAsEachEditionPrintsThem`
and three new cross-reference arms). `ZeroLengthLiteralMoveTests` expects `§2014:14.9.24.2 SR5` at 2014.

**Not done (PB6488 S7).** COBOL1560 and COBOL1707 (the screen module), and the EC-REPORT-INACTIVE run-time text, as the retry directive says.

Targeted tests: Unit assembly whole, 46212 passed, 0 failed; Conformance `WiseOwlRefusal_*` and the MOVE and intrinsic classes, 13554 passed, 0 failed.

### PB6894: the debugging re-identification, the overlap prefill and GR9's element moves as emit-tree nodes

**Mechanism.** Three of the MOVE shapes kb/Work PB6894 still left on the text path, each its own statement shape of
`MoveEmitter.EmitReceiver`: a receiver identified again at its store for a debugging section, an overlapping MOVE's prefill,
and the §2023:14.6.9.2 element moves after a GR9 group move.

**Re-probe.** On this tree (build 0 warnings 0 errors), `pb5385-debug-receiver-identified-at-store` at --std 85 wrote
`var __ident0 = CobolPosition<PositionUse.Subscript>.Read(SUB, _P_9);` and the store `CobolTable.At(X.XE, (__ident7 = …)) = …` as
text: `IdentifyInto` spelled the assignment into the local as a `CSharpLocal` name, which no tree states, so `EmitReceiver` sent
every identified receiver to the text. `pb1907_overlap_move`'s `JR = CobolString.WindowInto(JR, 1, 2, "  ");` and
`pb1144_dyn_move_elements`' `for (long __vlm0 = 1, __vlm0n = Math.Min(…); …)` were text too: the `For` node stated one declarator.

**Fix shape.**
- The freeze of a debugged reference declares each identification local as a `LocalDecl` of family Debugging where `PlaceTree`
  builds the fragment, and declares it to `PlaceTree` (`PlaceIdentification.FreezeIntoLocals`); any other fragment keeps the text
  hoist under the same name. `IdentifyInto`'s place names `IdentifyingLocal` / `IdentifyingCell` (`Roslyn/LocalNames.cs`), which the
  text spells as the assignment it always was and `PlaceTree` builds as a `Store` into the declared local. `EmitReceiver` asks the
  identified place's node (both arms of the zero-length route too); SET Format 1 (`SetNodes.TryIndexes`, the sibling arm of
  §1985:VI.6.23.4 GR3d) stores into the identified receiver instead of refusing it.
- The LeadingSpaces prefill of a JUSTIFIED RIGHT receiver is a Move node before the store (`MoveEmitter.TryOverlapPrefill`). The
  four in-place kinds stay text: every operand they reach is a REDEFINES view's window or a reference-modified slice (PB6878), an
  image-held numeric receiver (PB6890) or a native one decoded through `NumericRenderer.CarrierOfImage`.
- `For` states several declarators of one type (the checker holds the type, the C# printer prints one declaration, the IL printer
  initializes each in order). `PlaceTree.OccurrenceCount` is `PlaceRenderer.OccurrenceCount`'s twin; `Math.Min(long,long)` joins
  `base-library.members.txt`. `MoveEmitter.ElementLoopHeadOf` and `ElementLoop` build each pair's loop as a Move `For`, the body the element MOVE's nodes
  or the one hatch of its text. No local is hoisted: the bound is the loop's second declarator, as the text wrote it.

**Inherited lead fixed.** kb/Work PB6999's review (R1-1, R2-1): `RecordAreaStoreTests.NoCallerDiscardsTheStatementAPrimitiveReturns`
read lines with a regex and missed `if (…) io.EmitImageInto(…);` and a void `=> seqIo.EmitImageInto(…);`. It now reads the syntax
(an invocation that is an expression statement, or the arrow body of a void method or local function), and
`TheDiscardScan_SeesEachDiscardingShape` plants both shapes.

**Goldens.** None: a behaviour-neutral conversion. `MoveIdentificationNodesTests`, `ElementMoveLoopTests` and `IlPrinterTests`' `Sum`
hold the shapes.

**Rows.** None (`closes_rows: []`); kb/Work PB6894 stays open for its other shapes.

