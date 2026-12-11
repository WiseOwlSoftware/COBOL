## Entry 4673 — 2026-12-11 07:38 PST — PB5922: the STRING and INSPECT function-usage reason cites the rule of the edition; PB6878: a REDEFINES view's byte window and a slice's read as PlaceTree nodes

### PB5922: the STRING and INSPECT function-usage reason cites the rule of the edition

Re-probe (`STRING FUNCTION INTEGER(N) ...` and `INSPECT FUNCTION INTEGER(N) TALLYING ...` at --std 85, 2002, 2014, 2023):
COBOL1626 printed `§2023:15.2 4), 5) and 6)` at every edition, and STRING's closing rule at 2002 and 2014 printed `§2023:14.9.43.3 SR1`.

Fix: `IntrinsicArgumentRules.FunctionUsageReason` takes the edition and chooses through `EditionInfo.Cite`: §2002:15.1 GR2/GR4-GR6, §2014:15.2 items 2, 4-6, §2023:15.2 GR2/GR4-GR6, each quotation checked with `cite.py --check` (OK). COBOL-85 has no function-type rule, so its reason carries no citation. `StringUnstringBinder.Sr1Reject` now cites §2002:14.8.39.2 SR1 and §2014:14.9.39.2 SR1 (both checked). Callers: STRING (StringUnstringBinder), INSPECT SR1 and SR2 (StatementValidation).

Goldens: `pb5922-string-function-usage-{2002,2014}` and `pb5922-inspect-function-usage-{2002,2014}` (refused with COBOL1626 naming the edition's function-type rule); the four ran Passed in Conformance.trx. The 1985 and 2023 arms are unchanged in value (pb3665 goldens still pass).

Not done: the other 2023-only STRING/INSPECT citations without 2002/2014 arms (PB6488's sweep), COBOL1560, COBOL1707, the EC-REPORT-INACTIVE text (PB6488 S7).

### PB6878: a REDEFINES view's byte window and a slice's read as PlaceTree nodes

**The mechanism.** `PlaceTree`, the emit-tree twin of `PlaceRenderer`'s place access, refused every window or view place by name. Converted families
that reach one through `TryRead`/`TryWrite` (MOVE, DISPLAY, SET and the rest) kept its text. The retry of the note (`kb/Work/PB6878/2026-12-11-examined.md`)
asked for windows and slices. This change does the windows and a slice's read. A store into a slice waits for its storing families (see below).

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
- A reference-modified slice reads as `CobolString.RefMod` (§2023:8.4.3.3.4 GR5b, GR5c). Its store was built as the splice too, but the oracle showed IL moving in 8 cases
  (pb5211-read-into-edited-refmod, pb3512_group_sender_national_bit_slice, 1985-GR-XI_1_1-p1). READ INTO and the group MOVE fit the value to the receiving item's
  width before they call `Write`, where the text fits it to the slice's run-time length. So the store is refused by name, and the text stays until those fits ask the slice.
- The text's `Received` rule is now the predicate `PlaceRenderer.RecordsReceipt`. The tree's window store refuses exactly the views that predicate names.

**Oracle.** `python scripts/arch/compare_oracle.py --conversion --families <all>`:
`=== ARCH-ORACLE: CONVERSION — 520 of 24673 cases moved their tree and/or C# text and nothing else: the Roslyn IL and the diagnostics are identical (baseline 0701ec44c425, ...) ===`.

**Tests.** `PlaceTreeTests` holds the slice read, the refused slice store and the static and instance cell bridges. `PlaceTreeDriftTests` now compares byte-window views, with census floors `ByteWindowView` and `ByteWindowViewSubscripted`: 6,948 places compared, 0 mismatches.
The targeted unit run (PlaceTree, EmitFamilies, RuntimeRefs, the printer, the window, store, ref-mod and position drift classes): `Passed!  - Failed:     0, Passed:   217, Skipped:     0, Total:   217`.

**Left for later, by name:** coded windows, receipt-recording stores, BASED-displaced offsets, and a store into a slice. No conformance row moves: this is a behaviour-neutral conversion.

