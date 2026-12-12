## PB6244 step 2 landed (2026-12-11): the options record and the four extractions; the note is landed

Branch of operator group B. One commit each, the §4 oracle (`python scripts/arch/compare_oracle.py`, baseline the merge base 350130d9b2,
24698 cases) `IDENTICAL` after every one:

1. `FrontendOptions`, the one immutable options record (`NistTestName`, `DialectLevel`, `Permissive`, `InitialFormat`, `Inputs`,
   `RecordsListing`, `CopySearchPaths`); `FrontendDriver(FrontendOptions)` holds it and `AddCopySearchPath` is deleted. Every caller changed
   (`CompilerDriver.NewFrontend`, 66 test files); `FrontendDriver.Options` is how a test reads what a compilation asked for.
2. `DebuggingLineSyntax` (static): the §1985:VI.7.3 reporters, `ReportMisplaced`, `ReportBreakingTheProgram`, `ReportBreakingTheProgramAsSource`.
3. `GroupParse`: `LexAndParse`, `LexAndParseOnce`, the two token and tree screens, `NewParser`, `ParseCopyOf`.
4. `TextStages` (public: it owns `LeftDirectives`): `Run` (was `RunTextStages`), `Normalize`, `Preprocess`.
5. `ImplicitOpFixedPoint`: the §2023:14.9.28.4 GR14 loop, `SpeculationBound`, `LocateEndPerform`.

`FrontendDriver` is now the composition (`Parse` reads the source and runs `ImplicitOpFixedPoint` over a `TextStages` and a `GroupParse`);
nothing in it forwards to an extracted type. The DESIGN-architecture-review §8.3 row records it; the older docs and the source comments that
named the moved members now name their new homes. The eight source-reading drift tests that opened `FrontendDriver.cs` read the file that holds
the rule now; the 12 inventory rows whose `code-location` named a moved member were repointed through `record_verdicts` (retire and re-cite;
`audit_witness_loss.py --check`: 0 unexcused, 16 retired).
