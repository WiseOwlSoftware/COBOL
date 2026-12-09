## Entry 4129 — 2026-11-28 21:55 PST — The STRING, UNSTRING and VALIDATE class-closed positions become OperandPositions rows; VALIDATE refuses a deferred operand (PB6384, PB6397, PB6395); PB6253: one whole-group parse pass, run only by the reservation gate loop; PB6278: one enumeration of the name set for the hiding questions and OtherThanData

### The STRING, UNSTRING and VALIDATE class-closed positions become OperandPositions rows; VALIDATE refuses a deferred operand (PB6384, PB6397, PB6395)

Wave 20262194 group B, three R2 findings of the PB1754 review with one root, the statement binders' private operand
screens.

**PB6384, the register.** The four integer positions of STRING and UNSTRING (STRING WITH POINTER identifier-4,
§2023:14.9.43.3 SR7; UNSTRING WITH POINTER identifier-7, §2023:14.9.48.3 SR6; COUNT IN identifier-6 and TALLYING IN
identifier-8, SR5) were asked by `StringUnstringBinder.StrUnstrIsInteger`, a private predicate fixed twice in that copy
alone (PB543, PB5734), and VALIDATE identifier-1's class closure (§2023:14.9.50.3 SR2) was a hand test in
`ValidateBinder.ScreenValidateOperand`, restated in `Expand`. `OperandClasses` gains `UnscaledIntegerItem`,
`MessageTagItem`, `ObjectItem`, `PointerItem` and `OtherClassItem`, so `OperandClassScreen.ClassesOf` gives every Table 2
class a member and a closure written as exclusions is a row. Five rows join `OperandPositions` (`StringPointer`,
`UnstringPointer`, `UnstringCountIn`, `UnstringTallying`, each COBOL1651 with its 1985 rule; `ValidateIdentifier`,
COBOL4778); each position makes one `Screen` call and the private tests are deleted. The self-review found the screen's
reference-modified description citing 2023's rule ("alphanumeric or national") at `--std 85`; it now cites
§1985:IV.4.3.8.4.4 GR5 there. VALIDATE's elements (GR2) and SEND's
integer operands (`CommunicationBinder.IsIntegerItem`) ask the new `OperandClassScreen.IsIn`. Codes are unchanged; the
messages take the register's wording. `OperandClassScreenDriftTests` holds 11 rows against nine shapes (a trailing-P
integer and a pointer added; the pointer selects SET Format 7 and is held to "refused"). Three inventory rows
(SR-13.18.60.3-10, SR-14.9.43.3-7, SR-14.9.48.3-5) were re-anchored by a record_verdicts batch (3 rows, 3 witnesses
retired, GAP 1 -> 1).

**PB6397.** `ValidateBinder.Expand` and STRING's SR5 INTO screen ask `ItemCategory.IsEditedCategory`.

**PB6395.** Re-probed: `VALIDATE A LINAGE-COUNTER` compiled with only the COBOL1756 "aborts the run unit" warning and ran
`DONE`, skipping the register. `ScreenValidateOperand` now refuses a deferred special register under SR1 (COBOL4777) and
reports any other deferred shape through `PlaceOrReported` (COBOL0899), so no member of the implicit series (GR3) is
dropped. Witness `pb6395-validate-special-register-operand` (refuse-at 2002, 2014, 2023). The sweep found no other
implicit-series binder that drops a deferred operand.

Targeted tests: Unit `FullyQualifiedName~DriftTests` and the door tests, 30620 passed; RepoDrift
`SpecTraceabilityInventory`, 22 passed; Conformance (VALIDATE, STRING, UNSTRING, SEND and refmod cases and their screen
tests), 1618 passed, the new golden's three refusals among them. The neutrality oracle (`compare_oracle.py` against the base
ee11a40ed040): every differing case is a reworded diagnostic with the same code at the same position, plus the three
added pb6395 cases; no emitted C# differs.

### PB6253: one whole-group parse pass, run only by the reservation gate loop

**The mechanism.** Every round of the §2023:8.9 gate loop (`ReservationGateRewriter.ParseToFixpoint`) parses the whole
stream once and frees a gated word from the round's declarations and from its syntax errors' offending tokens. Which tokens
a round reports is its error recovery's. The pass was written per caller: `Frontend.ParsePass` (SLL under
`BailErrorStrategy`, then LL under `CobolErrorStrategy`) for the group's parse and its copies, and an inline lambda in
`FragmentParse.ParseUnit` (one LL pass under ANTLR's `DefaultErrorStrategy`) for a parameterized skeleton re-parsed from
the external repository. So the same text could be read two ways, and every change to the pass (PB396's speculative SLL
rule, the listener order) had to be made twice. `Frontend.ParseCopyOf` also rebuilt the first offender with
`FirstOffender` and `Tee`, though the gate's `OffenderWitness` already held the offenders.

**Re-probe.** At base 9ee2c7f381 the two copies were as the note describes (`Frontend.cs` ParsePass/ParseCopyOf/FirstOffender/Tee,
`FragmentParse.cs` ParseUnit). The repository's sweep for `.compilationUnit()` found those three call sites and no other.

**The fix.** `CobolTokenStream.ParsePass` is the one pass (seek, reset, the SLL-then-LL pair, the reading's listener and the
gate's witness on the authoritative pass only). `ParseToFixpoint` calls it itself and takes the caller's per-round listener
factory (null for a reading that only asks whether the text parses), so no caller can hand the loop another pass. It returns
`GatedParse(Tree, Offenders)`, the last round's tree and offending tokens. `Frontend.ParsePass`, `FirstOffender` and `Tee`
are deleted; `ParseCopyOf` reads its first offender from the result; `ParseUnit` recovers under `CobolErrorStrategy` and
reads its verdict from `NumberOfSyntaxErrors`. DESIGN-architecture-review §8.4 and DESIGN-frontend-grammar (the
token-level reservation gate) name the pass.

**Tests.** `ReservationGateParseEntryDriftTests` is rewritten: `compilationUnit()` is called only in `CobolTokenStream.cs`,
and the pass only by the loop. `GroupParseAgreementDriftTests` (new) parses three free-form groups at 2002 (a freed data-name,
index-name and paragraph-name) through the front end and through `ParseUnit` and asserts equal tree shapes and TokenRetypes.
A mutation that put `ParseUnit` back on the default strategy left the agreement cases green. The structural test is the
guard, and the agreement test pins the boundary.

**Neutrality.** `compare_oracle.py`: `=== ARCH-ORACLE: IDENTICAL — 23833 cases (baseline 9ee2c7f38153, new 635317ceebe9-dirty) ===`;
`compare_oracle.py --parse`: `=== PARSE-ORACLE: IDENTICAL — 23833 cases (baseline 9ee2c7f38153, new 635317ceebe9-dirty) ===`.

**Self-review.** Architecture: one pass, one caller, and the pass lives beside `Parser`/`Prepare`, the place every reading
gets its parser. Code: the old `FirstOffender` kept a null offending symbol where `Offenders` skips it, and the first
non-null token is the same either way. Performance: each round builds its listener before the SLL try, one small object per
round where the old code built it only on the LL fallback. Duplication: none left (sweep above).

**Targeted tests.** Unit filter (gate, token stream, edition reads, words, repository, parameterized, debugging lines,
embedded blocks): `Passed! - Failed: 0, Passed: 327`. Conformance filter (parse oracle, parameterized, repository,
debugging lines, embedded): `Passed! - Failed: 0, Passed: 102`. `work.py check`: 5442 items well-formed. `semgrep/verify.py`: PASS.

### PB6278: one enumeration of the name set for the hiding questions and OtherThanData

The R2 finding `reference-resolution-2--duplication--f1#1` (kb/Work PB6278) still held on this tree (base 9ee2c7f381).
The cross-class nearest-declaration ranking was written twice. `SymbolTable.NearestInNameSet` ranked the name set as
declared. `SymbolTable.Declarations.OtherThanData` ranked its own list, `NonConditionDeclarationsOf` (constant, index,
file, report, cd-name), plus a condition-name arm, with its own `Offer`. Only prose and `GlobalNameClassDriftTests` kept
the arm order in step. PB4713 and PB5973 each had to add their class to both lists.

**The two lists asked different questions, so a single shared list would change behaviour.** The resolver ranks every
declaration, hidden or not, at the unit's tiers. OtherThanData ranks what a reference written in a scope can still name:
- its index-name and condition-name arms read `IndexCandidates` and `TryResolveCondition`, which see the method tier
  (§2023:11.7.4 GR5);
- a hidden GLOBAL file or report is not an answer;
- an index-name that the qualifiers reach none of ranks at `int.MaxValue`.

**The fix keeps one enumeration and offers it in two views.** `NearestInNameSet` takes `Scope? referencedIn`:
- null ranks the set as declared, which is what every hiding question already asked;
- a scope ranks what a reference there can still name, over the new `SymbolTable.ReferenceableOtherThanData`.

Each class is one arm that holds both views:
- the file arm calls `FileNamed` at `NameReach.Visible` (as named) or `NameReach.Qualifier` (as declared, hidden or not);
- the report arm drops a hidden report only when a scope is given;
- the constant arm carries `DeclarationRefused` in both views. Only OtherThanData's callers read it.

The resolver rejects a referenceable question that asks for a class with no referenceable arm (`ArgumentException`).
OtherThanData now makes one call: index-name only when a data-name is left standing, otherwise
`ReferenceableOtherThanData`. These are deleted: `NonConditionDeclarationsOf`, OtherThanData's `Offer` and
`SymbolTable.ReportNameDepth`, whose only caller was the deleted list.

**There is one arm order now, and it is OtherThanData's: condition-name after cd-name.** A tie at one depth is a
§2023:8.3.2.2 conflict, already reported at the declaration. In such a tie every OtherThanData refusal still names the
class it named before. In the as-declared view, a condition-name tied with a constant-, index-, file-, report- or
cd-name now yields to that other class, which changes only the hider that such a conflict's hiding refusals name.

The moved index comment cited §2023:8.4.6.2.1 GR2 for "qualification is applied over the whole set". GR2 is "If only
one item is identified"; the qualification rule is GR1, and the comment now cites GR1 (checked with cite.py).

**Drift test.** `GlobalNameClassDriftTests` now pins one list: OtherThanData asks the resolver over
`ReferenceableOtherThanData`, `SymbolTable.Declarations.cs` has no `Offer` of its own, and the referenceable view reads
`IndexCandidates(name, qualifiers, scope)`, `TryResolveCondition(name, scope,`, `NameReach.Visible` and
`_hiddenReportNames`. The file asks are now `FileNamed(`.

Docs: `docs/INTERPROGRAM_DESIGN.md` described the ranking as `DataBinder.NonDataDeclarationOf` and
`DataBinder.NonConditionDeclarationsOf`, which were long gone. `docs/rearchitecture/DESIGN-listing.md`'s caller table
for `IndexCandidates` also named the deleted list. Both now describe the current shape.

No golden: the change is behaviour-neutral, and no inventory row is affected (`closes_rows: []`).

Verdicts:
- `=== ARCH-ORACLE: IDENTICAL — 23833 cases (baseline 9ee2c7f38153, new 9ee2c7f38153-dirty) ===`
- targeted unit filter (GlobalNameClass, SymbolTableDeclarations, NameTableOwnership, CapacityRegisterReference,
  UserWordDeclaration, DataBindStateBoundary, SymbolEntry, DataBinderNameReference): `Passed! - Failed: 0, Passed: 58`

