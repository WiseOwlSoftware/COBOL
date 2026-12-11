## Entry 4646 — 2026-12-10 18:24 PST — PB6980: the module's units are values the program shell builds; the skeleton unit is nodes; PB6488 slice S1: the report writer's two-arm Cite calls name the 2002 and 2014 clauses

### PB6980: the module's units are values the program shell builds; the skeleton unit is nodes

Wave 20262453 group B (account mythos), kb/Work PB6980 and PB6907.

**The mechanism.** `ProgramEmitter.Emit` built the module through the writer's unit mechanism: `CodeWriter.StartUnit` sliced one recording into units,
`Declare` attached a type to the current slice and `ToModule` assembled the module. The OO units wrote into the same writer, so converting any one of them
changed a signature the others shared (the reason wave 20262435 D stopped). The re-probe at 2ffd19e291 confirmed it: `ProgramEmitter.Emit` and
`OoEmitter.EmitSkeletonUnit` were both on the hatch ratchet.

**The fix.** The writer holds no module, unit or declared type: `StartUnit`, `Declare`, `DeclareModule` and `ToModule` are deleted. `ProgramEmitter.Emit`
builds the `ModuleDecl` and states every `EmitUnit` itself, each with the code its producer left at the module's top level and the `TypeDecl`s it returned.
A producer that still writes a unit's text opens the new outermost run, `CodeWriter.OpenUnit()`, and returns its `Close()`: `OoEmitter.EmitTypeHalf`,
`EmitClassInterfaces` and `EmitInterfaceUnit` (a class unit's body is a `Block` of its halves' runs). The program class, the host entries, the registrar and
`Main`, and the atom table return their types. The skeleton unit is nodes: a public `StaticClass` carrying its repository attributes through
`RepositoryAttributeNodes`, and the two text renderers it used are deleted. The module's writer (`new CodeWriter(textInUnitsOnly: true)`) refuses an
operation outside every run, so text no unit holds fails loudly. `EmitEmptyEntry` takes no writer and leaves `EmitFamilies.Doors` for ProgramShell's members.
The analyzer's list of non-raw writer methods drops `Declare` and `DeclareModule`; the module's builder reads `CodeWriter.TextRecords`, a property.
`docs/rearchitecture/DESIGN-emit-tree.md` section 5 states the design.

**Proof.** `compare_oracle.py --conversion --families ProgramShell,ObjectOrientedUnits`: 472 of 24530 cases moved their tree and/or C# text and nothing else;
the Roslyn IL and the diagnostics are identical. The ratchet test named exactly the two members that left it; none joined. Tests that recorded a fragment
through `ToModule` now use `RecordedFragment`, and `CodeWriterTests` holds the new rules (a unit run is outermost, a member may stand in it, the module's
writer refuses text outside every run, a unit prints its types after its body).

**PB6907 item 1** (a local-function node) was re-measured and not taken: its text is written only in the doors `EmitDispatchMethod` and
`EmitUseMachinery`, its consumer (the OO method) stays text around it, and its IL half is Roslyn's closure conversion of a capturing local function
(addendum `kb/Work/PB6907/2026-12-10-item1-not-taken-w20262453b.md`).

**Self-review.** Architecture: one unit mechanism, the module's builder's; a producer opens only its own unit run. Code: the unit order, the host-entry name
scope (skeleton names still reserved) and the empty bodies the IL printer requires are unchanged. Duplication: the skeleton's text renderers are gone with their
caller. Performance: no hot path touched.

### PB6488 slice S1: the report writer's two-arm Cite calls name the 2002 and 2014 clauses

**Re-probe.** The note's mechanism holds at this tree for the report writer: at `--std 2002` and `--std 2014` a page limit of 10000
printed `ISO §2023:13.18.39.3 SR5`, a repeated GLOBAL clause `ISO §2023:13.14.2`, a NEXT PAGE in a page heading `ISO §2023:13.18.35.3 SR8`
(each from a two-arm `EditionInfo.Cite` / `CiteRule` / `CiteRuleByChain` call). The ratchet counted 86 such calls in
`Binding/ReportSectionBinder.cs` (78) and `Procedure/Verbs/ReportWriterBinder.cs` (8).

**Fix.** Each call carries its 2002 and 2014 arms, every locator checked with `scripts/spec/cite.py --check` in its own edition (76 rules, rule items and
formats; the editions number differently, 2002 CONTROL is 13.16.15 and 2014 is 13.18.16, and inside 2002's SUM clause 2023's SR4/SR5/SR7/SR8 are
SR3/SR4/SR6/SR7). A chain call (18 of them) keeps its derived 1985 arm: `CiteByChain` and `CiteRuleByChain` take `y2002` and `y2014`, and the RULE CHAINS audit
reads a chain call that carries them. A message fragment that spells its clause carries the same fragment per edition; where an edition words the rule
differently (the CONTROL operand's subscript rule: 2002 "may be qualified", 2014 "shall not be subscripted"; the UPON operand's qualifier; the 2023 NOTE of
8.4.3.3.3 SR5, absent from 2002 and 2014) the fragment says what that edition says. `ReportNameVerb` carries SR1 of INITIATE and TERMINATE per edition, and
`ReportOccursDependingRule` cites §2014:13.18.38.2 SR10 at 2014 (it cited the 2023 clause). `ReportEntryReferenceRefused` builds its section rule per edition
and the two column-placement messages share `ColumnPresentWhenRule`.

**Baseline.** `TwoArmCiteRatchetDriftTests.Baseline` 662 to 576, exactly the 86 calls removed. `ReportSectionDecompositionDriftTests.DriverMembers` 102 to 101 (two identical constants became one method).

**Goldens.** Eight refusals at their edition, each expecting its own clause: `pb6488-s1-page-limit-over-9999-{2002,2014}`, `pb6488-s1-global-clause-repeated-{2002,2014}`,
`pb6488-s1-next-page-in-page-heading-{2002,2014}`, `pb6488-s1-code-national-constant-{2002,2014}`. `pb780-code-national-constant` expected the 2023 clause at 2002 and 2014 and is the
2023 refusal now.

**Self-review.** Architecture: one mechanism, the call's own arms; no wrapper. Full code: every 2002 and 2014 arm was produced by substituting each §2023 key by its checked
counterpart, then the sites whose wording differs were written by hand; no §2023 clause remains in a 2002 or 2014 arm of these files. Duplication: `ColumnPresentWhenRule`
replaced two copies. Not in S1 (`kb/Work/PB6488/2026-12-10-s1-report-writer-done.md`): plain message text naming §2023 with no Cite call.

