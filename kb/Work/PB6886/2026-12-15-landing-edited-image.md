# PB6886: the edited forms, the image-stored receiver and the floating-point group image are nodes (landing, 2026-12-15)

This file stands beside the note (CLAUDE.md rule 8). It lands the last shapes the note owns and closes it.

- **Re-probe** (main b89010fd61): `MOVE A TO PE` with PICTURE EDITING rules, `MOVE A TO FE` (`PIC +9.99E+99`), `MOVE A TO L1` (LOCALE), `MOVE "123" TO ME`,
  `MOVE ALL "5" TO ME` (2014), `MOVE A TO G.N1` for a leaf of a group used as a whole and `MOVE F2 TO G` were text, e.g.
  `G.N1 = CobolNum.FormatImage((long)(CobolNum.Store(A, 2, _P_3, CobolRounding.Truncation)), _P_3);`. Each probe's run output and the Roslyn IL of its
  assembly were identical before and after the change, at 2023, 2014 and 1985.
- **Built** (`Verbs/NumericMove.cs`): `EditRules`, a PICTURE EDITING phrase's rules (§2023:13.18.40) as an `ArrayInit` of `new CobolEdit.EditRule(…)` or a typed `null`,
  the one argument the mask edit, the float edit and both de-edits pass, so `DeEdited` and `DecimalSent` no longer refuse rules either; `Edited`'s LOCALE arm
  (`CobolLocaleEdit.Format`); `FloatEdited`, a floating-point edited receiver (`CobolEdit.FormatFloatStore`, its `Int128`, `UInt128`, `double` and `CobolDec`
  overloads, `FloatEditedEntry`); `EditedImage`, the one edited receiver arm for every sender a native receiver takes, alphanumeric and national senders included;
  `EditedFill` (§2023:14.9.25.4 GR6d.3.b, §2023:8.3.3.6.4 GR2); `ImageReceiverCarrier` and `ImageOfCarrier`, a fixed-point receiver stored as its image (the native
  store narrowed to its carrier, then `CobolNum.FormatImage`). `Verbs/GroupMove.cs#NativeImage`: a floating-point sender's IEEE bytes (§2023:13.18.60.4 GR15) and an
  unsigned 16-byte sender's `UInt128` overload, so a group MOVE from either is a node.
- **Re-verdict**: "a floating-point edited sender with a currency string" has no legal source. A floating-point edited picture holds no currency symbol
  (§2023:13.18.40.6 Table 10's row E has no cs column; the compiler says COBOL1658), so `DecimalSent` drops the refusal.
- **Handed on**: the 1985 and 2002 sign holder's sender capture (`A is var __sg0 ? … : default!`) needs a var pattern with a designation in both printers: kb/Work
  PB7241. A floating-point item stored as its image is reachable only as a window or a view: kb/Work PB6878. Every computed sender (an arithmetic expression, a
  function, the wide and exact lanes, a literal past 18 digits into a floating-point receiver, a compiler-synthesized literal past `Int128`) is the arithmetic
  expression families' conversion (the plan's package 2-5), not a MOVE shape: its value is `NumX` text until those families are nodes. `ConvertSource`'s numeric
  arms stay for those callers, so the closing condition's "deleted with their last caller" moves with them.
- **Finding (not changed, behaviour-neutral):** at 2014, `MOVE ALL "5" TO FE` with `FE PIC +9.999E+99` displays `+5.000E-06`, from
  `ElementaryMoveConverter.FillNumber`'s 5 at scale 6 (`FormatFloatStore((Int128)(5L), 6, …)`, the text's value and the node's alike). Whether that is the value
  the fill rule gives a floating-point edited receiver is not adjudicated; it is worth one.
- **Proof**: `python scripts/arch/compare_oracle.py --conversion --families Move --base b89010fd611a4410ad8649d3b9714344d0f439e1` printed `=== ARCH-ORACLE: CONVERSION — 870 of
  25821 cases moved their tree and/or C# text and nothing else: the Roslyn IL and the diagnostics are identical (baseline b89010fd611a, new b89010fd611a-dirty) ===`, exit 0.
  `dotnet test tests/WiseOwl.Cobol.Tests.Conformance`: 31975 passed, 0 failed. `dotnet test tests/WiseOwl.Cobol.Tests.Unit`: 44650 tests, 0 failed after a clean build
  (the one red of the first run, `RecordedBuildPathTests`, was this session's scratch generator-output path recorded in a stale PDB). RepoDrift's
  `UnconvertedCSharp` tests: 2 passed, no count changed. New unit tests: `NumericMoveTests.TheEditedForms_AreMoveStatementNodes`,
  `AFillIntoAnEditedReceiver_IsAMoveStatementNode`, `AnImageStoredReceiver_IsItsEncodedStore_AsMoveStatementNodes`,
  `GroupMoveTests.AFloatingPointSender_OfAGroupMove_IsItsStorageImage`.

**Sites (this landing):** `src/WiseOwl.Cobol.Lowering/Verbs/NumericMove.cs#TryBuild`, `#EditedImage`, `#EditedFill`, `#EditedSender`, `#FloatEdited`, `#FloatEditedEntry`,
`#EditRules`, `#Edited`, `#DeEdited`, `#DecimalSent`, `#ImageReceiverCarrier`, `#ImageOfCarrier`, `#NarrowingCarrier`, `#NativeCarrier`;
`src/WiseOwl.Cobol.Lowering/Verbs/GroupMove.cs#NativeImage`; `tests/WiseOwl.Cobol.Tests.Unit/Lowering/Tree/NumericMoveTests.cs`, `GroupMoveTests.cs`;
`docs/rearchitecture/DESIGN-emit-tree.md`.
