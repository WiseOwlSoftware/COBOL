## Entry 4482 — 2026-12-07 05:51 PST — Typed access paths, the Carrier-to-EmitType map and the tree place builders (PB6869, PB6838 P1a-1)

PB6863 stopped at the shared dependency closure of the MOVE and SET conversion: every family that reads or writes a data item needs a typed access path and a tree-typed place. This package is that
closure's first half (the runtime catalogue, PB6870, is the second), counted as infrastructure apart from MOVE and SET's own conversion.

**Typed segments.** `AccessSegment` now carries `Type`, a `StorageType` (closed model fact: `Scalar(Carrier)`, `Record(StructName)`, `Array`, `DynTable`, `Cell`, `CarrierPointer`) for the storage the path
designates after the step. All nine segment kinds have it: a root, a local root, a member, a fixed table step, a dynamic table step, a cell table step (always a table of cells), a cell backing (always the
character string), a carrier's value and the carrier's pointer root. The binder fills it where it builds the segments (`PlaceBuilder`, `PlaceCursor`, `WindowScope`, `ItemIdentification`, the
INITIALIZE, CORRESPONDING and intrinsic walks) from the item (`StorageType.OfField`, `OfElement`), the same facts `CSharpTypes.EmitFieldType` spells. `FormalCarrier.Root` takes the carrier's type.

**One map.** `CarrierTypes.Of(Carrier)` and `StorageTypes.Of(StorageType)` (`Lowering/Tree/StorageEmitTypes.cs`) are the only places a carrier becomes the tree's `EmitType`. `PlaceTreeTests` holds the
printer's spelling of each carrier kind to the text twin `CSharpTypes.EmitType` (the twin is deleted with the last unconverted emitter).

**Tree place builders.** `PlaceTree` (`Lowering/Roslyn/PlaceTree.cs`) builds `Read`, `Write` and the path of an elementary or table-element place (and `CountRead`, `PositionOf`) as `EmitBuilder` nodes. A root is
a field of the program class (instance through `this`, or static by the unit's `StaticRootFields`/`StaticIndexCells`), a struct member a field read through the struct's address, `CobolTable.At` a by-ref call
whose result is a `DerefPlace`, a dynamic element `RefSending` or `RefReceiving` by direction, a carrier's value the getter and the setter of its property. `PlaceTree` names each runtime member through PB6870's generated `RuntimeRefs` (this branch is stacked pb6863 <- pb6870 <- pb6869; an interim reflection importer was written first and deleted on the merge). The C# printer gained the rules those nodes need: a struct receiver prints as the struct's place, a by-ref
call as an lvalue, an `in` argument without a keyword, `get_X`/`set_X` of a runtime type as a property read and assignment, and the inferred type argument of `CobolTable.At` and `OmittedFormal`.

**Proof.** `PlaceTreeDriftTests` compares the C# printer's text of the tree with `PlaceRenderer`'s text for every elementary and table-element place of every 12th conformance-suite case (a fixed rule,
ordinal path order) plus the carrier-resident-formal program: 5,882 comparisons (reads and writes), 5,882 exact, with root, member, fixed table, dynamic table and carrier-value segments seen. 27
places decline by name (a bit or national group's store). `PlaceTreeTests` covers what only a cell-backed area reaches (local root, cell table, element cell, cell backing, both directions), the
OCCURS DEPENDING five-argument form, the carrier's accessor, and the refusals (a guarded root, a pointer displacement, an undeclared local).

**Self-review.** Architecture: one map, one builder, facts on the model and no C# text in a bound node. Code: `AccessSegment` is closed, so a new segment kind is CS8509 in `PlaceTree.Step`. Performance: the catalogue references are static readonly fields, built once. Duplication: the text and tree place renderers coexist until P1a-3 deletes `PlaceRenderer.Read/Write/RenderPath` and `PositionRenderer.Render` with the last caller.

**Found on the way.** Five tests of PB6863's head were already red and are fixed here (their pins and exemptions): `ThrowArmRatchetDriftTests` (four printer files unpinned), `BasicLetterDriftTests`
(`char.IsLetterOrDigit` in `IsPrimaryText`), `EmittedGlobalNameDriftTests` (`WiseOwl.Cobol.Runtime` compared with metadata), plus the three new ones the model type raised.

