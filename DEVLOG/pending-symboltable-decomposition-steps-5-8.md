## The SymbolTable decomposition, train B (steps 5 to 8): the group tier and the comparisons leave the type, every report leaves the namespace, the leaf tables stand on ElementEntries

DESIGN-architecture-review §8.3 (10) (kb/Work PB6476) decomposes `SymbolTable` in thirteen steps run as three trains
(kb/Work PB6476/2026-11-29-three-trains.md). This is train B, steps 5 to 8, stacked on train A's head (caf95c9936, with
origin/main merged and train A's audit fix c3afd99305 merged after step 6), one commit per step with
`python scripts/arch/compare_oracle.py` after each. Every step is behavior-neutral: each oracle compares the step's tree with
main (2a2adcbe4846), so it proves trains A and B together.

**Step 5, kb/Work PB6477 (8481d66cdb).** The compilation group's last nested types became top-level types of
`Binding.NameTables`: `EntryStore.cs` (the store with its occurrence ledger folded in, `NameEntry` (was `Entry`),
`NameDeclaration<T>` and the ids `SymbolId`, `OccurrenceId`, `ICandidateEntries`), `FunctionUnitNames.cs` (was `UnitNames`),
`ExpansionNames.cs` with `FormalSubstitution`, `UserWordCensus.cs`, and `DeclarationRefusals.cs` (the enum and the two
report-once sets, held by the element's table as `SymbolTable.Refusals`). Of the two store members answering `object` that
train A left to this step, `EntryStore.LinkedSince` is gone: `VerifyPairing` takes the bound statement and the link mark and
walks `BoundStores.StorePositionsOf` over the sites linked since it, inside the store, in the same order. `NameEntry.Symbol`
stays `object` by decision (the identity key of a heterogeneous store; a base type over every declaration class would be
read by no one), and `IdentificationAnswerDriftTests.Unanswering` names it with that reason. Ratchet: nested types 18 to 10,
name-keyed fields 36 to 34. `=== ARCH-ORACLE: IDENTICAL — 23858 cases (baseline 2a2adcbe4846, new 14a97a1f8eda-dirty) ===`

**Step 6, kb/Work PB6478 (7c64c503bd).** The name comparisons that read no table became `CorrespondingMembers<T>`,
`NamesakeCounts`, `LinkageNames` (static, with `AddressedNames`), `EndMarkerNames` (`Agrees`, `NamesAny`) and
`PreBindConstants` (`Identify`, was `IdentifyConstantBeforeBind`). `PreBindConstants.cs` and `EndMarkerNames.cs` kept their
members' indentation, so git kept their rename records and the two rows citing `PreBindConstants.cs#ValueOf` were re-spelled.
`SymbolTable.IdentifyHeaderOperand` reads the element's data-names and stays until step 12. Ratchet: nested types 10 to 7,
static members 28 to 16. `=== ARCH-ORACLE: IDENTICAL — 23858 cases (baseline 2a2adcbe4846, new 8481d66cdb86-dirty) ===`

**Step 7, kb/Work PB6479 (da58ee7814).** The store answers and a pass reports, with no exception. `RepositoryPrototypeBinder`
(`Binding/`) resolves the REPOSITORY specifiers and reports REPO-1 and COBOL2969; it has two entries, not the design's one,
because every caller interleaves the program and function resolutions with other work (design corrected). The table keeps the
specifiers in declaration order, `NamesContainingDefinition` and one write per resolution. The SR1 comparison is the fact
`RepeatOfRepositorySpecification` (the first externalized name, and the first as written when the repeat differs), reported by
the data binder. `OoNameResolution.Resolve` (`Oo/`) words what `ObjectClassNames.WhyUnresolved` answers, the closed
`OoNameUnresolved`. `SumCounterOperand85` answers `SumCounter85` and `ReportSectionBinder.SumCounterOperand85` reports the
ambiguity for its two callers. `ReenteredConstant` answers the re-entered constant and `ConstantEntryBinder` reports the cycle.
The new pin, `NameTablesReportNothingDriftTests` (no classification file: no method of `EditionContext` or `DiagnosticBag` is
invoked in the namespace, no sink is an argument, none is made, each shown refused by a planted compilation), found two
reporters the design did not list: `IsRefusedProgramReference` and `IsRefusedFunctionReference` called
`EditionContext.NoteCauseReportedEarlier`, which counts an error recorded. The table now answers the fact and the four binder
sites ask the sink. `PreBindConstants` also folded a concatenation into an `EditionContext` of its own; `ConcatFolder.FoldOrNull`
makes that sink now. 36 inventory rows re-sited their witnesses (batches 2023: 26 rows, 2002: 10 rows, GAP unchanged; one
2023 row's prose site restated). Ratchet: static members 16 to 15.
`=== ARCH-ORACLE: IDENTICAL — 23858 cases (baseline 2a2adcbe4846, new 2fc7ddf56f8f-dirty) ===`

**Step 8, kb/Work PB6480 (71491c894e).** `ElementEntries` is one element's handle on the group's entries (enter, the entry of a
symbol, join a later answer, record each written form); `SymbolTable.Entries` replaces its `_entries`, `GroupEntries`, `Enter`
and `EntryOf`. `RecordData`, `NoteRedefinesWritten` and `RecordRedefinition` stay on the table until step 12, since each asks
the data-name table (design corrected). `ConfigurationNames` (with `ConfigurationClassNames<T>`), `CommunicationNames`,
`PropertyNames` and `DebugRegisterNames` are types over it, each taking the value slice it writes (never the `DataBinder`); the
element's table composes them as `Configuration`, `Communication`, `Properties` and `DebugRegisters`. The cd-name, PROPERTY and
DEBUG-ITEM files kept their rename records. The configuration file's did not hold, so its 16 rows (8 at 2023, 5 at 2002, 3 at
1985) were re-sited. `SymbolTableConfigurationNamesTests` became `ConfigurationNamesTests`. `DataBindStateBoundaryDriftTests` and
`GlobalNameClassDriftTests` follow the new owners. Ratchet: nested types 7 to 6, name-keyed fields 34 to 28, static members 15
to 11. `=== ARCH-ORACLE: IDENTICAL — 23858 cases (baseline 2a2adcbe4846, new da58ee7814b4-dirty) ===`

**What the self-review looked for.** One owner per job (the reporters each moved to one member outside the namespace); no
forwarder (the callers changed, none keeps the old name); allocation on hot paths (the record overloads are the same
expressions, `VerifyPairing`'s `Skip` runs only under the pairing oracle); and no second copy of a rule (the cascade fact and
the sink call are written once per caller pair). Tests at step 8: the Unit filter (binder, listing, OO, repository, report,
special-names, configuration and the moved types) `Passed! - Failed: 0, Passed: 8848`; RepoDrift `Passed! - Failed: 0,
Passed: 264`. `code_read_landing.py --base origin/worktree-agent-aa162a7d62be7ae73`: no stored code read names code train B
moves (the 25 1985 reads against main are train A's).
