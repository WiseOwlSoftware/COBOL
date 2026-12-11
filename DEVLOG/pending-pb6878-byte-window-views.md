## PB6878: a REDEFINES view's byte window as PlaceTree nodes

**The mechanism.** `PlaceTree`, the emit-tree twin of `PlaceRenderer`'s place access, refused every window or view place by name. Converted families
that reach one through `TryRead`/`TryWrite` (MOVE, DISPLAY, SET and the rest) kept its text. The retry of the note (`kb/Work/PB6878/2026-12-11-examined.md`)
asked for windows and slices. This change does the windows, the larger half; the slices are the next group.

**Re-probe.** On the base (0701ec44c4), `PlaceTree.Read` of a `RedefViewPlace` threw `UnbuiltPlaceException`. `PlaceTreeDriftTests` compared no view.

**The fix.**
- A `RedefViewPlace` of no `Coding` reads as `CobolString.Window(backing, (int)(offset + 1), width)` and stores as `backing = CobolString.WindowInto(...)`,
  with the backing reached receiving on both sides (§2023:13.18.44.4 GR1, §2023:8.5.1.9.3). `GroupImage` and `WriteGroupImage` take the same arms for a group view.
- `PositionOffset` builds as a `long` tree. A bounded term's index is `CobolTable.Subscript` (§2023:8.4.2.3.4 GR2, with §2023:13.18.38.4 GR7's data-name-1 test
  for an occurs-depending level), the same form as `PositionRenderer.RenderIndex`.
- The first oracle run failed the tree checker on 77 cases. A cell-backed class's backing (`_redef_X` over an EXTERNAL, ADDRESS OF or BASED cell) is a
  by-reference property, not a field. `OoEmitter.CellBackingBridges` is now the one answer for which names those bridges are and which are static. The
  declarations (`ExternalBackings`, `PointerBackings`) and `PlaceTree.Member` both read it.
- The C# printer prints a static getter of the class it prints by its name alone, the same way it prints a static field. This keeps `PlaceTreeDriftTests` exact for a
  static ADDRESS OF bridge (pb234).
- The text's `Received` rule is now the predicate `PlaceRenderer.RecordsReceipt`. The tree's window store refuses exactly the views that predicate names.

**Oracle.** `python scripts/arch/compare_oracle.py --conversion --families <all>`:
`=== ARCH-ORACLE: CONVERSION — 518 of 24673 cases moved their tree and/or C# text and nothing else: the Roslyn IL and the diagnostics are identical (baseline 0701ec44c425, ...) ===`.

**Tests.** `PlaceTreeDriftTests` now compares byte-window views, with census floors `ByteWindowView` and `ByteWindowViewSubscripted`: 6,948 places compared, 0 mismatches.
The targeted unit run (PlaceTree, EmitFamilies, RuntimeRefs, the printer, the window and store drift classes): `Passed! - Failed: 0, Passed: 181`.

**Left for later, by name:** coded windows, receipt-recording stores, BASED-displaced offsets, and the reference-modified slice. No conformance row moves: this is a behaviour-neutral conversion.
