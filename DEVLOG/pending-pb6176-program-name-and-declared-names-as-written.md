## PB6176: a program-name, and every other declared name, prints as written at 2002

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
