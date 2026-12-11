# PB6878: a REDEFINES view's byte window is built (2026-12-11)

`PlaceTree` now builds the read and the store of a REDEFINES view whose window is the byte window (a `RedefViewPlace` of no `Coding`), the retry `2026-12-11-examined.md` asked for, first half:

- **Read:** `CobolString.Window` of the class's one backing at the view's 1-based start and width (§2023:13.18.44.4 GR1), `PlaceRenderer.ByteWindowRead`'s form.
- **Store:** `CobolString.WindowInto`, the backing reached RECEIVING on both sides (§2023:8.5.1.9.3), `PlaceRenderer.ByteWindowWrite`'s form. `GroupImage` and `WriteGroupImage` take the same read and store for a group view.
- **The offset:** `PositionOffset` (origin + Σ (index − 1) × stride) is a tree of `long` values; a bounded term's index is the checked `CobolTable.Subscript` (§2023:8.4.2.3.4 GR2; an occurs-depending level adds data-name-1's test, §2023:13.18.38.4 GR7).
- **A cell-backed backing** (EXTERNAL, ADDRESS OF, BASED) is a by-reference property over its cell, never a field: `OoEmitter.CellBackingBridges` is the one answer to its name and its storage duration, which the declarations and `PlaceTree.Member` both read. The C# printer prints a static property of the class it prints by its name alone, as it prints a static field.

`compare_oracle.py --conversion`: 518 of 24,673 cases CONVERTED, the Roslyn IL and the diagnostics identical (baseline 0701ec44c425). `PlaceTreeDriftTests` compares byte-window views too, at a constant offset and at a subscripted one (census floors `ByteWindowView`, `ByteWindowViewSubscripted`).

**Still refused, by name:** a coded window (bit, national, pointer slot, dynamic slot, variable-length group); a store through a view whose receipt is recorded on a pointer-located class's cell (`PlaceRenderer.RecordsReceipt`, the `StorageCell.Received` block); a view whose offset starts at a BASED pointer's displacement (`PositionPointerOffset`, the pointer family's); and the reference-modified slice (`RefModPlace`), the second half of the retry. Decorators, bit and national groups and the method formal's guarded root stand as the note and `2026-12-11-examined.md` assign them.
