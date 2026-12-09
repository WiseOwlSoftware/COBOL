## Entry 4170 — 2026-11-30 03:32 PST — PB6295: the schema constructor states the positional half of the repository schema once; PB6338 waits for PB3252; The program-pointer store relation is asked in one place, in the regime the passing mode selects; The front end's Pipeline folder and the runtime's Cldr folder agree with their namespaces; Frontend is FrontendDriver

### PB6295: the schema constructor states the positional half of the repository schema once; PB6338 waits for PB3252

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

### The program-pointer store relation is asked in one place, in the regime the passing mode selects

kb/Work PB6342 (R2 finding procedure-binding-6--duplication--f1#4). The data-pointer half of the restricted-pointer store
relation had one predicate (`StrongTypeModel.DataPointerStore`, PB2625). The program-pointer half was written three times:
`SetPointerBinder.PointerAssignmentReason`, the `SET ... TO ADDRESS OF PROGRAM` arm (`SetAddressBinder.BindSetProgramAddress`
and its `RestrictedReceiverNeedsPrototype` helper) and `PtrBinder.AddressConformanceReason`. The argument copy took no passing
mode and applied §2023:14.8.2.3.2 GR4b's both-or-neither rule to every mode.

**Re-probe (Debug build of this tree, `--std 2023`).** A nested program `PB6342C` with `01 F USAGE PROGRAM-POINTER` (unrestricted)
and `CALL "PB6342C" AS NESTED USING BY CONTENT ADDRESS OF PROGRAM PBT6342P` (a program-prototype in the REPOSITORY) was refused
COBOL1688 "one is a RESTRICTED program-pointer and the other is not restricted ...", and so was the BY VALUE spelling. By the
standard the argument conforms as `SET F TO ADDRESS OF PROGRAM PBT6342P` would (§2023:14.8.2.3.3 GR2), and SR22 of §2023:14.9.39.3
constrains only a restricted receiver, so both are legal. BY REFERENCE of the same pair stays refused (GR4b of §2023:14.8.2.3.2).

**Fix.** `PrototypeSignatures.ProgramPointerStore(regime, receiverPrototype, receiverSignature, senderPrototype, senderSignature)`
returns `None`, `ReceiverRestricted`, `SenderRestricted` or `SignaturesDiffer`. `ProgramPointerRegime.Set` is SR22 (an
unrestricted receiver meets no condition; a restricted receiver needs a restricted sender of the same signature) and
`ProgramPointerRegime.ByReference` adds the symmetric half. The three SET routes ask the Set regime; `AddressConformanceReason`
takes the `CobolPassMode` its two callers hold (`ParameterConformance.CheckArgument` passes `arg.Mode`; `OoBinder.OoBindInvocationArg`
derives it: the formal's BY VALUE, a written BY CONTENT, else BY REFERENCE) and its message names the clause of the regime it
asked. The predicate lives with the signature compare it needs (`PrototypeSignatures`; the Model layer reaching `CalleeSignature` was a new
Model-to-Binding edge the architecture ratchet refused). `StatementBinder.SignaturesDiffer` moved to `PrototypeSignatures.Differ` and every
caller (CallBinder, the SET binders, SymbolTable cref comments, DESIGN-external-repository) changed with it. The function-pointer
arms (SR20) keep their own rule, which asks only the signatures, and call `PrototypeSignatures.Differ`.

**Goldens.** Accepted from 2002: `pb6342_restricted_address_content_value_unrestricted_formal` (BY CONTENT and BY VALUE restricted
address to an unrestricted formal, and BY CONTENT to a restricted formal of the same signature). Refused, 2002/2014/2023:
`pb6342-call-content-unrestricted-address-restricted-formal` (SR22: restricted formal, unrestricted sender) and
`pb6342-call-by-reference-restricted-address-unrestricted-formal` (GR4b). `ProgramPointerStoreDriftTests` runs the
restricted/unrestricted matrix through both regimes and holds the four routes to the one predicate.

**Rows.** SR-14.9.39.3-22 and GR-14.8.2.3.3-2 were CONFORMS and keep their verdict; `closes_rows` is empty with the reason recorded.

**Gate.** `=== BUILD-LOCAL GATE: GREEN — Conformance 29,472/29,472 ran · Unit 43,101/43,101 ran · RepoDrift 253/253 ran · Characterization 37/37 ran` at 483fdb966d (run 000002-20261128T050053Z); the first gate (000001) was RED at preflight on ArchitectureEdgesDriftTests (a new Model-to-Binding edge), fixed by moving the predicate into PrototypeSignatures and ratcheting the fallen StatementBinder pair.

**Review findings answered (wave 20262216 group B, after the replay onto main fffe4ea635).** R1-1: the INVOKE route had no
witness, so two INVOKE goldens now carry it through §2023:14.9.23.3 SR5c:
`pb6342_invoke_restricted_address_content_value_unrestricted_formal`, accepted from 2002 (BY CONTENT and BY VALUE each print SET),
and `pb6342-invoke-by-reference-restricted-address-unrestricted-formal`, refused COBOL0828 at 2002/2014/2023. R1-2:
`AddressConformanceReason` cited COBOL-2023's clauses at every edition, so all six of its citations now go through
`EditionInfo.CiteRuleFrom2002`. At 2002 and 2014 the class-pointer paragraphs are unnumbered prose, so the message cites the
clause. `PointerArgumentCitationTests` pins both regimes at three editions. The addendum
`kb/Work/PB6342/2026-11-30-review-r1-findings.md` lists each citation.

### The front end's Pipeline folder and the runtime's Cldr folder agree with their namespaces; Frontend is FrontendDriver

kb/Work PB2246 and PB2247, two move-rename waves of the PB2119 program (DESIGN-architecture-review §8.2 rule 1, folder equals
namespace), plus the two review findings on the replayed PB6342 branch.

**PB2246.** `src/WiseOwl.Cobol.Frontend/Pipeline/` declared the root namespace `WiseOwl.Cobol.Frontend`. Its four files now
declare `WiseOwl.Cobol.Frontend.Pipeline`. The R2 finding filed on the note (CA1724: the type `Frontend` matches a namespace
segment, so callers wrote `Frontend.Frontend`) is fixed in the same change. The type is `FrontendDriver`, beside the compiler's
`CompilerDriver`, and its file is `FrontendDriver.cs`. A script rewrote the qualified spellings, and the build found each file
that needed `using WiseOwl.Cobol.Frontend.Pipeline;`. Two passes reached 0 errors and 0 warnings. The tests' alias
`CnFrontend`, which existed only to dodge the clash, is gone. The renamed file moved the code-locations of 14 inventory rows, so
three `record_verdicts` batches re-sited them, retiring each old witness: 2023 8 rows, 2002 2 rows, 1985 4 rows. Each batch
changed every row it submitted, and GAP is unchanged. The edges file places `frontend.pipeline` at the new namespace and re-keys
PB2407's two tolerated rows. PB2407's Removes line follows, and so do the drift tests that read the file by path,
`semgrep/verify.py` and the live docs. Addenda tell the open PB6243 and PB6244 the new names.

**PB2247.** The runtime's `Collation/CLDR/` is `Collation/Cldr/`, its namespace's segment. Because the rename differs only in
case, `git mv` went through a temporary name. The source paths follow (the csproj `Include`, `RuntimeConfig`'s source pointer,
`pack-cldr-collation.py`'s default output, the READMEs and docs). The embedded resources' logical names and the site directory
`Collation/CLDR/` beside the application keep their spelling: both are published run-time contracts (`PackResourceName`,
PublicAPI.Shipped.txt).

**Not done here: PB2333** (the CobolParserCoreBase extract). It is a grammar wave with its own oracle (`compare_oracle.py
--parse`) and a performance finding of its own (the quadratic `LA(i)` window scans). That is a second mechanism, and it
remains open for its own dispatch.

**Targeted tests.** Unit `Drift|Cldr|PointerArgumentCitation|Directive|Copy|Listing`: `Passed! - Failed: 0, Passed: 31735`.
Unit `Cldr|Collation|RuntimeConfig|Locale`: `Passed! - Failed: 0, Passed: 417`.

