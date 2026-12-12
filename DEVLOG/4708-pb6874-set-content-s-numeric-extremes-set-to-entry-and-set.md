## Entry 4708 — 2026-12-12 10:55 PST — PB6874: SET CONTENT's numeric extremes, SET TO ENTRY and SET TO ADDRESS OF FUNCTION as emit-tree nodes; PB6176: a program-name, and every other declared name, prints as written at 2002

### PB6874: SET CONTENT's numeric extremes, SET TO ENTRY and SET TO ADDRESS OF FUNCTION as emit-tree nodes

Wave 20262471 group A, a staged step of the SET family's conversion (kb/Work PB6874; the note stays open until the family flips).

**Re-probe.** On main 82c1fa3d3b every suite case naming SET CONTENT, ENTRY, ADDRESS OF FUNCTION or an object-reference SET was compiled with `--emit-tree`
and its raw statements traced back to their source lines. `SET CONTENT OF n TO FARTHEST-FROM-ZERO` (and NEAREST-TO-ZERO) into a fixed-point item was text
although the same value written as `MOVE 9999.99 TO n` was a Move node, and every `SET … TO ENTRY` and `SET … TO ADDRESS OF FUNCTION` was text.

**The mechanisms.**
- Format 15's numeric arm: `SetContentBinder` binds the extreme (§2023:14.9.39.4 GR32, GR36) as the sender of a `BoundMove`, a `BoundComputedOperand` over a
  `BoundNumLiteral`. The numeric MOVE's nodes took only a `BoundNumericLiteral`, so the store fell to the text. `NumericMove.LiteralText` is now the one test of a
  literal sender, the source's or the binder's (no float carrier: that literal renders on the binary64 lane), asked by `Sent`, `FixedPointSender` and `FloatOf`.
- ENTRY and ADDRESS OF FUNCTION: `SetNodes.TryEntry` and `TryFunctionAddress` locate the unit once (`ProgramRegistry.EntryOf`, `FunctionAddressOf`) by the literal or
  by the identifier's characters in the edition's spelling (`SetNodes.UnitName`; §2023:8.4.3.13.4 GR1, §2023:8.4.3.12.4 GR1), store the pointer into each
  receiver in order (§2023:14.9.39.4 GR16, GR14) and screen a function of a compile-time signature first. With the not-found condition (or, under a screen,
  EC-FUNCTION-PTR-INVALID) checked, the raise is `EcEmitter`'s text and the statement keeps its text. `AlphanumericMove.HoldsItsCharacters` is now the one test of an
  item whose read is its characters, shared by the alphanumeric MOVE's sender and `UnitName`.

**Kept as text, with owners** (DESIGN-emit-tree.md): Format 5 (the OO units have no `EmitContext.Tree`), the checked raises, a float or past-`Int128` extreme, and
the shapes the note already lists.

**Proof.** `compare_oracle.py --conversion --families Move,Set,PointersAndAllocation --base 82c1fa3d3b`: `=== ARCH-ORACLE: CONVERSION — 70 of 24752 cases moved
their tree and/or C# text and nothing else: the Roslyn IL and the diagnostics are identical (baseline 82c1fa3d3bec, new 9211e2a9d6b4-dirty) ===`. The text's discard
`_ = __ppNfN;` of the unread flag has no node and no Release IL. No golden: the conversion changes no behaviour, so no conformance row moves.

**Tests.** `SetNodesTests.ANumericContentExtreme_IsTheNumericMovesStoreAsNodes` and `AUnitLocatedByName_IsPointerStatementNodes` (new); targeted Unit
`Passed! - Failed: 0, Passed: 514`; RepoDrift `Passed! - Failed: 0, Passed: 28`.

**Self-review.** One literal rule (`LiteralText`) instead of a second literal arm; one characters rule (`HoldsItsCharacters`) instead of a copy of the alphanumeric
sender's predicate; the EC flags are read once per statement in `PtrEmitter` and handed to the nodes; nothing allocates on a hot path beyond the nodes themselves.

### PB6176: a program-name, and every other declared name, prints as written at 2002

**The mechanism.** At `--std 2002` the lexer spells a word holding a letter 2002's Annex D does not fold (U+10A0) with a private-use
stand-in, the comparison key. Earlier landings made the data item, file, clause-operand and listing data-map readers print the word as
written; the re-probe on this tree (`PROGRAM-ID. P<U+10A0>G.`, `cobol p.cob --std 2002 --listing on`) still printed `P<U+E1D4>G` in the
page heading and the PROGRAMS map, and `program 'P<U+E1D4>G': COMMON may be specified only in a CONTAINED program` once COMMON was added.

**The fix.** `BoundUnit.WrittenName` carries the PROGRAM-ID or FUNCTION-ID token's written spelling (`CobolWordRule.WrittenSpelling`) beside the
comparison `Name`; the program's symbol-table entry and every diagnostic about a unit print it. `SourceUnitFacts` names each listing unit as
written, and `EndMarkerPass` quotes its names through `WrittenSource`. The sibling sweep renamed `Name` away on each declared-name model and let
the compiler list every reader: 218 message holes of `Condition88`, `ReportModel`, `CommunicationDescription`, `IndexDeclaration`,
`OoClassSymbol`, `OoInterfaceSymbol` and `OoMethodSymbol` now read a `DisplayName` (the written spelling where the declaring token carried one).
A hole was converted only when it is exactly the member access, so a CLR name, a key or a qualifier match keeps `Name`. The probes then showed
each arm clean: `class 'C<U+10A0>K': INHERITS FROM ...`, `a second method named 'M<U+10A0>X'`, `condition-name 'C<U+10A0>ND'`,
`RD 'R<U+10A0>P': the HEADING integer 12`. Program-prototype, function-prototype, configuration, class, interface, parameter and CAPACITY-register
entries enter the symbol table with their written spelling too. The program map's `AS` line stays the externalized run-time key.

**Goldens and tests.** Conformance case `pb6176-program-name-printed-as-written` (refused at 2002, 2014, 2023 with the written name);
`UndefinedNameWrittenTextTests` gains the program diagnostics, the listing program names and the class, method, condition and report theory.
The note closes; it claimed no inventory row (`closes_rows: []`, its reason recorded).

**Self-review.** Architecture: one written-spelling reader (`CobolWordRule.WrittenSpelling`), one display property per model, the comparison
spelling untouched for every lookup. Duplication: `SourceName` of a method reads `DisplayName`, no second copy. Performance: `WrittenSpelling`
returns the word unread for a word of basic characters. Kept as found: `ReturningCircularity` prints the interface names it also compares.

**The CIL admission census.** `BoundUnit.WrittenName` is a new public fact of the unit, so `CilAdmissionCensusDriftTests` pins it
(`CilAdmissionCensusPins`). `CilLowering.Admit` states no rule for it, as for `Name` and `DeclaredAt`: it is the spelling a listing
and a diagnostic print, and no back end reads it to decide what to emit.

