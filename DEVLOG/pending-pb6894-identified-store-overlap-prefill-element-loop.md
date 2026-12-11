## PB6894: the debugging re-identification, the overlap prefill and GR9's element moves as emit-tree nodes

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
