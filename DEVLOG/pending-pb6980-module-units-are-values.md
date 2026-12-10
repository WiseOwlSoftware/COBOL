## PB6980: the module's units are values the program shell builds; the skeleton unit is nodes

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
