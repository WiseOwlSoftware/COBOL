## PB6295: the schema constructor states the positional half of the repository schema once; PB6338 waits for PB3252

**PB6295 (R2 runtime-control-3--architecture, unify).** Re-probed on e14f118296. The positional half of every repository
schema attribute was written in three places, and nothing tied them together. `RepositoryAttributeRenderer.Application<T>`
took constructor arguments as an untyped `params object[]`. `RepositoryReader.Fields.Fixed<T>(int)` read them by index
literals, and `Position`/`Ordinal`/`Parent` read "the last two". `RepositorySchemaDriftTests` paired the writer with the
reader for settable properties only. So swapping the two `int` parameters of `CobolPrototypeDescriptionAttribute` would have
compiled, emitted and decoded the wrong prototype row with no test failing.

The fix is one mechanism, `Binding/Model/SchemaConstructor.cs` (in the model layer: the writer is code generation, which
may not depend on the binder; a first placement in `Binding/Repository` was the train-20261129T052059Z gate red,
`ArchitectureEdgesDriftTests`' new codegen -> binding edge). It reads each applied schema attribute's single
constructor once (cached by simple name, the only thing a metadata reader knows about an attribute), and each parameter is
named by the get-only property it initializes. The renderer's `Application(Type, Arguments, params (string Property, object
Value)[])` places each value by `nameof` of that property and refuses a missing, doubled or mistyped value, so a schema
change the writer missed fails the compile that writes the attribute. The reader's `Fixed<T>(string property)` reads by the
same name. The runtime's `RepositoryIndex` stays reflection-free (DESIGN-external-repository §15.5) and reads the assembly
record by position. A new round-trip test holds it to the constructor with a distinct sentinel per parameter.

The drift test now also holds that every constructor parameter initializes the get-only property of its name and type, and
that the renderer writes and the reader reads every constructor-initialized property (30 of them, beside the 80+ settable
ones). Its `nameof` scan now uses exact matches; the old substring `Contains` let `X.Name` match `X.NameSuffix`.

The census walk (tools/ArchCensus) learned the `typeof` rendering: an attribute a code generator names by `typeof` is one
it applies, so its constructor is emitted text. That was why R0-0203 to R0-0216 classed the live schema constructors as
unreferenced. DESIGN-external-repository §6.2 states the constructor rule; `Reachability.Rules["emitted-text"]` states the census one.

Measured: a census of this branch's commit 944a643aad (recorded to the scratch directory, not committed) names no member of a schema attribute in any reachability finding; the record at ea506a02d2 listed every constructor and the positional properties (`CallAbi`, `RuntimeVersion`, `Declaration`, `Formal`, `Ordinal`, `Position`). Unreferenced members fell from 94 to 76 between the two records.

Behavior: neutral for every well-formed entry. A decoded entry whose constructor-argument count differs from the schema's
is now refused as malformed instead of being read by offset.

**PB6338 (R2 data-binding-6, extract): not landed, blocked by PB3252.** An imported class's C# name reaches the output
both as symbol strings the backend writes and as the model's own C# type text (`ObjectRefDescriptor.ClrTypeName` into
`PicInfo.ClrType`, leak row L9, owned by PB3252). A model member cannot call a CodeGen renderer, so moving the spelling now
would leave two copies of it. The addendum `kb/Work/PB6338/2026-11-28-blocked-by-pb3252.md` records this. The wave adds
the net that landing will need: a class chain imported from assemblies named `class` and `struct`, so any reference site
the move misses produces malformed C# and the test fails.

Self-review: architecture (one positional reader, `SchemaConstructor`; the runtime keeps no reflection), full code (the
reader's formal and description accessors read the concrete attribute's own constructor, not offsets), performance (the
constructor table is built once; a name lookup per argument against frozen dictionaries), duplication (the index
literals are deleted, and the drift test reads the constructor rather than restating it).

Oracle: `=== ARCH-ORACLE: IDENTICAL — 23835 cases (baseline e14f118296a5, new 98f56ca94b07) ===`.

Targeted tests: Unit `Repository|Expansion|Imported` 934/934 passed; Conformance `ExternalRepositoryClassImportTests`
10/10 passed; semgrep verify PASS; `work.py check` well-formed; census self-test PASS (36 arms); RepoDrift `BackendContract|ArchCensusDriftTests|RoslynFreeSeam` 19/19 passed.

**Re-gated placement (wave 20262197 group A).** Train 20261129T052059Z's preflight was RED on this branch:
`ArchitectureEdgesDriftTests.EveryProductDependency_IsAllowedOrATolerated_ListedPair` named the new edge
`RepositoryAttributeRenderer -> Binding.Repository.SchemaConstructor` (compiler.codegen -> compiler.binding). The class moved to
compiler.model beside the repository records, and `BackendContract.Table` classifies its three name-keyed members as CLR
names. Targeted: RepoDrift `Passed! - Failed: 0, Passed: 261, Total: 261`; Unit `Repository|Expansion|Imported`
`Passed: 934, Total: 934`; Conformance `ExternalRepository` `Passed: 43, Total: 43`.
`NameTableOwnershipDriftTests` read the attribute-name table as a binder name table; `SchemaConstructor` joined the shape's
opaque types, and the opaque match learned to ignore a nullable annotation (`SchemaConstructor?` had escaped it). Unit
`Drift|Repository|Expansion|Imported|Listing`: `Passed! - Failed: 0, Passed: 31710, Total: 31710`.
