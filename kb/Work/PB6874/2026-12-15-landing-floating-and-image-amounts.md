# PB6874: SET's floating-point, decimal and image-held amounts, image-held index data items and a table reached through a cell as nodes (landing, branch emit-6874, 2026-12-15)

This file stands beside the note (CLAUDE.md rule 8). The note's status moves to `half`: the shapes SET owns are nodes, and the family flip in
`EmitFamilies` still waits on shapes other families own (below).

- **Re-probe** (base b89010fd61): `SET IX TO F2` (COMP-2), `SET IX UP BY F1` (COMP-1), `SET IX DOWN BY FB` (FLOAT-BINARY-64), `SET IX TO 2.0E0`,
  `SET P UP BY F2`, `SET SIZE OF D TO F2`, `SET CP TO F2` and `SET CP UP BY 1.0E0` kept `SetEmitter.LandAmount`'s and `PtrEmitter.EmitSetPointerUpDown`'s
  binary64 and decimal text, under native arithmetic and under ARITHMETIC IS STANDARD-DECIMAL. A census of the oracle capture (the text landing declares its
  `out long` inline) also found the index data item stored as its image (NIST IC106A `SET IDN1 TO IN1`, `SET IN1 TO IDN1`), amounts read through an
  identity-coded REDEFINES window (NC237A, IC207A, the 2002 CD-record cases) and Format 14 over a dynamic table in a storage cell (pb2280, pb1042, pb2094) as text.
  The probes printed `03 05 01` and `02 03 03 07` before and after.
- **Amounts on three lanes** (`SetNodes.AmountOf`, `Amount`, `AmountLane`): the exact scaled `Int128` as before; a floating-point literal's exact value
  (`NumericMove.FloatingLiteral`, §2023:8.3.3.3.3 GR5); a floating-point item's binary64 read (`NumericMove.FloatRead`, the MOVE's float sender's read made the
  one read both share; `NumValue.RealOfImage` for an item stored as its image), lifted under the decimal engine by `CobolDec.FromBinary64` or
  `FromApproximation` for the landing and the pointer (`NumericRenderer.LandedAmount`, `DecOperand`), never for SET SIZE. The landing calls `TryAmount`,
  `TryAmountReal` or `TryAmountDec`; the pointer `UpByAmount`, `UpByAmountReal` or `UpByAmountDec`; SIZE its `double` or `CobolDec` overload
  (§2023:14.9.39.4 GR2a.1, GR3, GR19, GR29, GR37). An integer literal past 18 digits is `NumericMove.Literal`'s `Int128.Parse`, so `SetNodes` no longer keeps its own
  literal reader, and the `long`-to-`Int128` widening is the runtime catalogue's operator (`RuntimeRefs.Int128.op_Implicit_Int64`), not a hand-built reference with
  the wrong role.
- **Image-held places:** `NumValue.IsImagePlace` (the item, a dynamic table's element, an identity-coded window) is the one set of places the windowed readers decode;
  an index data item holding its image is a receiver (`SetNodes.IsImageIndexItem`, `CobolNum.FormatImage` of the occurrence number, §2023:14.9.39.4 GR2b) and an amount.
- **Format 14 through a cell:** the table is `PlaceTree.PathValue` (the value its path designates), so `StorageCell.DynTableAt`'s result takes the call. An EXTERNAL
  area's cell, and a BASED item's dereferencing cell, are properties of the class, not fields: `PlaceTree` now reads such a root through its getter
  (`OoEmitter.CellProperties`), where it had named a field the class does not declare (the checker's B1 on pb4162 found it).
- **Proof.** `python scripts/arch/compare_oracle.py --conversion --families Set,PointersAndAllocation,Move --base b89010fd61` printed
  `=== ARCH-ORACLE: CONVERSION — 405 of 25821 cases moved their tree and/or C# text and nothing else: the Roslyn IL and the diagnostics are identical (baseline b89010fd611a, new b89010fd611a-dirty) ===`.

**Still text, each another family's:** an amount that is an arithmetic expression, a negated operand (NC140A's `UP BY -4` binds as `BoundNegate`) or an intrinsic
function (Arithmetic, IntrinsicFunctions); every SET in an OO class or method unit (no `EmitContext.Tree`, ObjectOrientedUnits); Format 5 (ObjectOrientedStatements);
ENTRY and ADDRESS OF FUNCTION with a checked not-found condition (ExceptionStatements); Format 7 with `ADDRESS OF` or a based receiver (PointersAndAllocation);
a receiver with object-property brackets or a frozen identification; a coded REDEFINES view or occurs-depending group as a conditional variable (PB6878).
The family flips when those land.

**Sites (this landing):** `src/WiseOwl.Cobol.Lowering/Verbs/SetNodes.cs#AmountOf`, `#Land`, `#FloatItem`, `#IndexItem`, `#IsImageIndexItem`, `#TryPointerUpDown`, `#TrySize`,
`#TryCapacity`; `src/WiseOwl.Cobol.Lowering/Verbs/NumericMove.cs#FloatRead`, `#FloatingLiteral`; `src/WiseOwl.Cobol.Lowering/Emit/NumValue.cs#IsImagePlace`, `#RealOfImage`;
`src/WiseOwl.Cobol.Lowering/Roslyn/PlaceTree.cs#PathValue`, `#RootField`; `src/WiseOwl.Cobol.Lowering/Verbs/OoEmitter.cs#CellProperties`; `docs/rearchitecture/DESIGN-emit-tree.md`.
