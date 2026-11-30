## The front end's Pipeline folder and the runtime's Cldr folder agree with their namespaces; Frontend is FrontendDriver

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
