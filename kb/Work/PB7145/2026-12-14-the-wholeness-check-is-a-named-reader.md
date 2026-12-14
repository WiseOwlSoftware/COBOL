# PB7145: the check that a deployment file is a whole assembly is a named reader of PE metadata

Found by the gate of the fourth landing-pipeline integration, at its preflight (run 000001-20261214T104440Z, 115.8 s in):

    === BUILD-LOCAL GATE: RED — PREFLIGHT RED: Unit WiseOwl.Cobol.Tests.Unit.RepositorySchemaDriftTests.
    RepositoryMetadata_IsReadOnlyThroughTheTwoHalves — fail-fast: ...; the whole population did NOT run
    Expected: ["IlDisassembler.cs", "MetadataNames.cs", "ObjectCodeMapReader.cs", "RepositoryIndex.cs", "RepositoryReader.cs"]
    Actual:   ["AssemblyPackager.cs", "IlDisassembler.cs", "MetadataNames.cs", "ObjectCodeMapReader.cs", "RepositoryIndex.cs", ...]

**Why.** The fix gave `AssemblyPackager` the check that a file of the compiler's own deployment is a whole assembly
(`WhyNotWhole`): it opens the file with `PEReader`, reads each section's extent against the file's length, and asks
whether the metadata is an assembly's. The drift rule of DESIGN-external-repository.md section 17.3 holds every source
file that names `PEReader` or `MetadataReader` to a list, so that repository metadata has two readers and no third.
The builder ran a subset of the Unit project (291 cases), which did not hold this class; the drift stage of the gate
runs all 529 drift classes of Unit and found it in under two minutes. Every other case of the drift stage passed:
31,530 of Unit's 31,531, and all of Conformance's 913, RepoDrift's 351 and Characterization's 39.

**The decision.** `AssemblyPackager.cs` is named in the rule's list beside the source listing's three readers, with its
reason: it reads the PE headers and whether the metadata is an assembly's, and no repository attribute. The other shape
was considered and not taken: asking the index half, as `AssemblyPackager.DeployRuntime` asks `RepositoryIndex.BuildOf`
for a file's build identity. `RepositoryIndex` is the runtime's public surface, so a new question there moves the
runtime's ABI pin to answer something no program asks at run time, and "is this file whole" already has one reader.

**Proof.** `dotnet test tests/WiseOwl.Cobol.Tests.Unit --filter FullyQualifiedName~RepositorySchemaDriftTests`:
`Passed!  - Failed: 0, Passed: 8`. The design's sentence names the reader (DESIGN-external-repository.md, section 17.3's
read-through rule).

**What the verdict line said** is filed on its own: the line read "no failed case's message names its cause" over a
message whose expected and actual lists named it (kb/Work PB7163).
