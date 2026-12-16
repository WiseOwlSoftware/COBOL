# PB6878: the bit, national and dynamic-length slot windows of a REDEFINES or cell-backed view as PlaceTree nodes (landing, branch emit-6878, 2026-12-15)

This file stands beside the note (CLAUDE.md rule 8). The note's status moves to `half`: some of the places it names are built, and others still refuse (below).
The branch is stacked on emit-6874 (kb/Work PB6874): a dynamic-length slot of an EXTERNAL area is reached through the area's cell. That cell is a property,
and PB6874's `OoEmitter.CellProperties` / `PlaceTree.RootField` read it through its getter.

- **Re-probe** (base 2ec520703c, emit-6874's head): `PlaceTree.Read` and `Write` refused every `RedefViewPlace` with a `Coding` ("a read through a BitWindow of a
  REDEFINES view"), so a MOVE, a record-area fill or a ROLLBACK that reached a USAGE BIT or national member of a Tier-B view kept its text.
- **Built** (`PlaceTree.Read`'s three arms, `CodedWindowWrite`, `SlotContent`, `Int32Of`): a `BitWindow` reads `CobolBits.ReadWindow` of the backing at its bit
  offset and stores `CobolBits.WriteWindow` of `CobolBool.Store(value, bits, false)`. Two bit members may share one byte (§2023:8.5.1.6.3, §2023:14.6.8.6).
  A `NationalWindow` reads `NationalImage.ReadWindow` at the view's 0-based offset and stores `NationalImage.WriteWindow`. A `DynSlotWindow` reads
  `CobolDynString.Agree(cell.DynAt(ordinal), max)`, which is §2023:14.6.13.2 GR5's agreement with this description; a national one goes through `NationalImage.FromStorage`.
  It stores `cell.SetDynAt(ordinal, value)` on the cell reached receiving (§2023:8.5.1.9.3). These are `PlaceRenderer.Read`'s and `WriteView`'s arms
  (§2023:13.18.44.4 GR1: one storage area, so every other byte is untouched). A view whose store records its receipt on the cell refuses, as the byte window does.
- **Proof.** `python scripts/arch/compare_oracle.py --conversion --families Move,Set,Display,FileInputOutput,...,Locale --base 2ec520703c` printed
  `=== ARCH-ORACLE: CONVERSION — 9 of 25821 cases moved their tree and/or C# text and nothing else: the Roslyn IL and the diagnostics are identical (baseline 2ec520703c70, new 2ec520703c70-dirty) ===`.
  The nine are the national and bit windows a converted MOVE, SORT/MERGE record fill and ROLLBACK reach (pb442, pb327, pb1880, pb3697 and others). No converted caller
  reaches a dynamic-length slot yet: each family's own place screen still refuses a `RedefViewPlace`.

**Still refused** (this note's lines): a pointer-class member's managed slot (`SlotWindow`; its carrier and null state are the item's text, `EmitElementType` and
`DefaultInitializer`); a variable-length group in a cell (`VarGroupWindow`, `RuntimeApi.CellVarStoreContiguous`); a store recorded on a pointer-located cell
(`PlaceRenderer.RecordsReceipt`); the store of an occurs-depending group's current extent through a slice (§2023:13.18.38.4 GR8a); the guarded root of a METHOD
formal (the OO units carry no tree); and a position of no stated type (the pointer family's).

**Sites (this landing):** `src/WiseOwl.Cobol.Lowering/Roslyn/PlaceTree.cs#Read`, `#Write`, `#CodedWindowWrite`, `#SlotContent`, `#Int32Of`; `docs/rearchitecture/DESIGN-emit-tree.md`.
