## Entry 4163 — 2026-11-29 22:45 PST — The SymbolTable decomposition, train B (steps 5 to 8): the group tier and the comparisons leave the type, every report leaves the namespace, the leaf tables stand on ElementEntries; SymbolTable decomposition, train C: steps 9 to 13 (PB6481 to PB6485); SymbolTable is one file, the composition

### The SymbolTable decomposition, train B (steps 5 to 8): the group tier and the comparisons leave the type, every report leaves the namespace, the leaf tables stand on ElementEntries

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

### SymbolTable decomposition, train C: steps 9 to 13 (PB6481 to PB6485); SymbolTable is one file, the composition

Train C of the decomposition DESIGN-architecture-review section 8.3 (10) designs (kb/Work PB6476 and its dated file
`2026-11-29-three-trains.md`). It is stacked on train B (steps 5 to 8), which is stacked on train A (steps 1 to 4), and the
branch lands all three. Each step is one commit, and each was proven by `python scripts/arch/compare_oracle.py` against main
dfbb5e33e2ab. Every expression that reaches a bound node, an entry, an occurrence or a diagnostic is the same expression it
was, now on the type that owns it.

**Step 9 (PB6481): `ProcedureNames`, `PrototypeNames`, `FileNames`.**
- `ProcedureNames` holds the element's, each method's and each section's paragraph and section definitions, and the one
  §2023:8.4.2.2 resolution `ProcedureNamed`, with its rule order unchanged. The nested generic map is now
  `ProcedureDefinitions<T>`.
- `PrototypeNames` folds `SymbolTable.Repository.cs` and `SymbolTable.Functions.cs` together: the program and function
  specifiers, the prototypes `RepositoryPrototypeBinder` writes, the containing definitions and the SR1 memory.
- `FileNames` folds in the record-key-names. It is built over the `FileSlice` and the `InheritedGlobals` slice.
- The recording funnels `IdentifyFile` and `IdentifyDataRecord`, and the `>>COBOL-WORDS` key `FunctionKey`, stay on the
  element's table.
- Members keep their names, so the inventory rows' prose still names what the rows cite.
- `=== ARCH-ORACLE: IDENTICAL — 23858 cases (baseline dfbb5e33e2ab, new abe51a0ef19a-dirty) ===`

**Step 10 (PB6482): `ReportNames`, `ConstantNames`.**
- `ReportNames` is built over the `ReportScope` slice, with the watermark gate and the dialect level passed in as facts.
- The report entries leave the table only as facts, `EntryDeclarations` and `NearestEntryDeclaration`. The walk that takes
  a string stays private (rule (3)).
- `ConstantNames` gets the current method and the on-demand bind as delegates, so it holds no binder.
- `=== ARCH-ORACLE: IDENTICAL — 23858 cases (baseline dfbb5e33e2ab, new 995af5ac03e3-dirty) ===`

**Step 11 (PB6483): `TypeNames`, `IndexNames`, `CapacityRegisterNames`.**
- `IndexNameTable` now has its own file.
- The SR6 chain and the cross-class hide are given to `IndexNames` once, at construction. No lookup allocates a delegate.
- `IndexCandidates` takes the reference's `CobolName`.
- The data-name half of SR30's duplicate is answered by the element's table; the register half by `CapacityRegisterNames`.
- `=== ARCH-ORACLE: IDENTICAL — 23858 cases (baseline dfbb5e33e2ab, new 33b68162abaf-dirty) ===`

**Step 12 (PB6484): `DataNames`, `ConditionNames`, `QualifierChains`.**
- `QualifierChains` holds the one SR4 walk and its three starts.
- `DataNames` holds the data-name multimap, the screen-names, the data entries, `TryResolve`, `Nearest` and the GR3
  narrowing `NearestDeclaring`.
- `ConditionNames` holds the condition-name multimap and its tiered lookup.
- *Design correction:* the candidate sets stay with the element's typed funnels. Each one joins classes the tables do not
  hold: the report section's entries, the COBOL-85 rival condition-names, and the name set.
- Step 4's pin is widened as the design said it would be: `OnlyTheClassTables_ReachAMethodsTables`.
- `=== ARCH-ORACLE: IDENTICAL — 23858 cases (baseline dfbb5e33e2ab, new 19473899f453-dirty) ===`

**Step 13 (PB6485): `NameSet`'s rows, `Declarations`, one file.**
- `NameSet` is one ordered array of rows: a `NameSetClass` flag plus a static arm. Its arms are the old arms, in the old
  order, with one tie rule.
- `Declarations` is now a top-level type. `NameTableOwnership` rule (4) reads it there.
- `SymbolTable` is one file and is no longer `partial`. The records its funnel answers moved to `IdentifiedName.cs`.
- The ratchet is 0/0/0, and `SymbolTable_IsOneFile_TheComposition` is the final pin.
- `=== ARCH-ORACLE: IDENTICAL — 23858 cases (baseline dfbb5e33e2ab, new a75fb4f209da-dirty) ===`

**The ratchet** counts nested types, name-keyed fields and static members, in that order. It went from 6/28/11 at train B's
head to 4/14/6, 2/8/5, 1/4/2, 1/0/1 and then 0/0/0.

**Inventory.**
- Where git kept a file's rename record against main, the rows citing it were re-spelled: 9 rows in step 9, 17 in step 10
  and 11 in step 11.
- The other rows were re-sited through `record_verdicts` batches: 11 in step 9, 1 in step 11, 18 in step 12 and 26 in
  step 13, across the 2023, 2002 and 1985 inventories.
- The GAP count did not change: 0 at 2023, 1127 at 2002, 0 at 1985.
- WITNESS LOSS is GREEN at every step.
- A prefix-replace bug in the re-site script truncated two of row GR-8.4.6.2.1-3's references. It was found by
  `SpecTraceabilityInventoryDriftTests` and restored before the step 12 commit.

**Self-review.**
- Architecture: one table per class, each built over `ElementEntries` and value slices or delegates. No table holds the
  `DataBinder`. `NameSet` reads its tables through the element's table it was made over.
- Code: every moved body is the old body.
- Performance: each new delegate is bound once, per table. `TieredNames` and `CobolName` are structs. The row arms are
  static lambdas.
- Duplication: `Nearest<T>` is written once, on `DataNames`, and `ConditionNames` asks it.
- Not run: the performance record comparison (`perf_baseline.py`, section 4 item 5) for step 12. The report says so.

**Tests at the head.**
- Unit filter (binder, listing, OO, repository, file, report, procedure, ...): `Failed! - Failed: 1, Passed: 11833`. The one
  failure was `binder-member-readers.json`, whose `IsAlphabetName` entry is now read by `Declarations`. After the entry was
  synced, `BinderMemberReadersDriftTests` re-ran `Passed! - Failed: 0, Passed: 2`.
- RepoDrift: `Passed! - Failed: 0, Passed: 270`.
- `drift_rules.py --check` renders 528 drift tests.

