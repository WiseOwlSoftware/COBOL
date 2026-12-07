## Entry 4463 — 2026-12-06 18:35 PST — The CIL back ends import every runtime and base-library reference from a generated catalogue (PB6850)

W1-9 of PB6838 plan r2 section 4.1. Before: `Backend.Cil` named runtime and BCL members through a hand-written `RuntimeCatalog` and
reflection (`typeof(...).GetMethod`), so a lowering could call a member nothing declared as callable, and a renamed runtime
member surfaced only when a program using it ran.

**The mark.** `[GeneratedCodeCallable]` (`WiseOwl.Cobol.Runtime`) now sits on every public type and member generated code
names, about 1,430 sites in 129 runtime files. It was applied mechanically by a Roslyn syntax tool that read the
`nameof`/`typeof` targets of `Lowering`, `PicInfo` and `Backend.Cil`, then closed over the D3 census below (the compiler's own
call sites are the list, not a second hand-kept one). Implicit constructors the emitters call (`StorageCell`, `BASE`,
`MethodReturn`, ...) became explicit, marked ones; a protected member a generated subclass calls (`__FACTORY_BASE.__Create`) is
admitted.

**The catalogue.** `RuntimeMembersGenerator` (an `IIncrementalGenerator` in its own analyzer project, `Backend.Cil.SourceGen`: an analyzer assembly runs every generator in every compilation that references it, so the bound-tree generator would have redeclared its marker attributes in `Backend.Cil`) emits
`Backend.Cil.Catalog.RuntimeMembers` from the marked symbols plus `Catalog/base-library.members.txt` (BCL members, one
canonical signature a line, each resolved against the references; an unresolved line is a build error, so a stale line cannot
linger). Entries carry the canonical signature text and the parameters' names and defaults. Overloads are named by parameter
types, and by return type where two share them (`op_Explicit_Int128_Returns_Int64`); entries that still meet on a name all
take their types' namespace-qualified names, and a name that meets another even then is a build error. No name depends on
order (review R1-2 found a `_2` fallback that a new overload could renumber; none was in use): `RuntimeMemberNamesDriftTests`
pins all 1,757 names in `runtime-member-names.txt`, and a generator test over a planted runtime shows a third overload moves
no existing name. A name `System.Object` owns gets a trailing `_`. `ReferenceImporter` refuses a declaring type instantiated
over any count but the arity its text states (review R1-3), so a forgotten `Func`2` argument list fails at COBOL compile time.

**One grammar, three writers.** `CatalogSignature` (symbol to text), `SignatureReader` (text to the seam's `Il*` references,
a core-library built-in becoming the seam's primitive) and the test-side `CanonicalSignatures` (metadata to text). The CIL
lowering (`ProgramLowering`, `StatementLowering`, `CilLowering`) and `ReferenceImporter` now take `MemberEntry`/`TypeEntry`;
`RuntimeCatalog` and every reflection lookup are deleted. The few compiler-data-driven lookups (repository attributes,
`NumProfile` members) go through `CatalogIndex`, which fails loudly.

**D3.** `RuntimeMemberCatalogueDriftTests` compiles a deterministic sample of the oracle population (every 60th case;
`WISEOWL_D3_STRIDE=1` for all) and fails with the paste-ready line of any member reference the catalogue lacks.
`WiseOwl.Cobol.ArchOracle memberrefs --out FILE` does the whole population and exits 5 on any miss; the nightly's new
`member-census` job runs it every day (review R1-1; 146 s at 8 threads on the dev host). It does not ride the gate's
differential capture, which compiles only the cases it cannot carry and never decides a verdict. The first census over 9,399 assemblies listed 399
missing references (290 runtime, 107 BCL and C# compiler attributes); the marks and manifest lines it named closed them.
`CilCatalogueDriftTests` now holds every entry to a definition in the reference assemblies instead of reflecting on the runtime.

Self-review. Architecture: one mechanism (the catalogue) with the generator, reader and test writer the only three places the
grammar lives, each pinned by the witness that round-trips it. Duplication: the old catalogue and its reflection helpers are
gone. Performance: entries are static properties constructing small records on demand, off any compile hot path; the
importer caches by signature text. Not changed: `RuntimeApi` (the C# printer's text) and `DataItem`/`PicInfo`.

