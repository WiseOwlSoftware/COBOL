# PB6234: the group tier (`SourceElementScopes`) and `RepositorySpecifierAnswers` leave `OoClassTable` (wave 20262280 group A)

This file stands beside the note (CLAUDE.md rule 8); the note's body is unchanged.

**Done (behavior-neutral):** steps 1 and 2 of `2026-12-02-step-1-override-resolver.md`'s list.
- The group tier: `Binding/SourceElementScopes.cs` owns the group `EntryStore` (`Entries`), the memoized §2023:8.4.6.4
  REPOSITORY scopes (`RepositoryScopeFor`), the §2023:8.3.2.2 censuses (`CensusOf(site)`, `CensusOf(method)`), the reference
  recorder (`RecordReferenceUse`, COBOL2692) and `SourceElementOf`. `BinderDriver.CollectUnits` makes it BEFORE the class table
  and hands it to `OoClassTable.Build`; the session carries it (`BindSession.Elements`) and seeds it into every binder
  (`DataBinder.Elements`), so `SymbolTable`'s entries, `UserWordDeclarations.RecordConfigurationNameUse` and
  `OoDataBinder.EnterMethodDeclarations` reach it without the OO table. The table keeps its one OO question,
  `MethodDefinedBy` (was `MethodAt`), and registers it once through `SourceElementScopes.LocateMethodsBy` from its constructor.
  A tier with no class table answers no method census, as a table no `Build` made did; the silent `false` of
  `RecordReferenceUse` on a table no `Build` made is gone (the tier always has its edition).
- It lives in `Binding/`, not `Binding/NameTables/` as the design row first said: `NameTablesReportNothingDriftTests` refuses any
  member of that namespace that holds an `EditionContext` or reports, and `RecordReferenceUse` reports COBOL2692. Design §8.3 (13)
  says so.
- `Oo/RepositorySpecifierAnswers.cs` owns §2023:12.3.8.3 SR6 / SR9 / SR16 (`UnansweredClassSpecifier`,
  `UnansweredInterfaceSpecifier`, `DeferPropertySpecifier`, `CheckPropertySpecifiers`, `ClassHasProperty`) with their state (the
  specifiers asked, the deferred PROPERTY specifiers), constructed over the table and the tier, one per session
  (`BindSession.RepositoryAnswers`, seeded as `DataBinder.RepositoryAnswers`).
- Re-sited inventory rows (record_verdicts batches, GAP unchanged): 2023 SR-11.3.3-2, SR-12.3.8.3-6, -9, -16, SR-14.9.49.3-16;
  2002 2002-SR-12.2.7.2-6, -16, 2002-SR-14.8.45.2-16.

**The next step:** 4 of the step-1 addendum's list, `OoClassTableBuilder` (`Build`, its local functions, `ScreenInheritsNames`).

**Sites (this step's diff):**
- `src/WiseOwl.Cobol.Compiler/Binding/SourceElementScopes.cs` (whole: a new file, the members it took from OoClassTable)
- `src/WiseOwl.Cobol.Compiler/Oo/RepositorySpecifierAnswers.cs` (whole: a new file, the members it took from OoClassTable)
- `src/WiseOwl.Cobol.Compiler/Oo/OoClassTable.cs` (`OoClassTable.OoClassTable`, `MethodDefinedBy`, `Build`: the moved members gone)
- `src/WiseOwl.Cobol.Compiler/Binding/NameTables/ObjectClassNames.cs` (`ObjectClassNames.ObjectClassNames`, `StandardBase`, `TryDeclareClass`, `DeclareInterface`, `DeclareParameterNames`, `ImportClass`, `ImportInterface`, `Lookup`, `ResolveSpecifier`, `Resolve`: the tier's entries, scopes and recorder)
- `src/WiseOwl.Cobol.Compiler/Binding/BinderDriver.cs` (`BinderDriver.Bind`, `CollectUnits`)
- `src/WiseOwl.Cobol.Compiler/Binding/BindSession.cs` (`BindSession.Elements`, `RepositoryAnswers`, `NewDataBinder`)
- `src/WiseOwl.Cobol.Compiler/Binding/DataBinder.cs` (`DataBinder.Elements`, `RepositoryAnswers`, the REPOSITORY specifier screens)
- `src/WiseOwl.Cobol.Compiler/Binding/NameTables/SymbolTable.cs` (`SymbolTable.SymbolTable`)
- `src/WiseOwl.Cobol.Compiler/Binding/UserWordDeclarations.cs` (`UserWordDeclarations.RecordConfigurationNameUse`)
- `src/WiseOwl.Cobol.Compiler/Binding/OoDataBinder.cs` (`OoDataBinder.EnterMethodDeclarations`)
- `src/WiseOwl.Cobol.Compiler/Binding/Repository/ExpansionPlacementPass.cs` (`ExpansionPlacementPass.Run`, `WrittenIdentity`)
- doc comments only: `Binding/ConfigurationStep.cs`, `Binding/NameTables/EntryStore.cs`, `Binding/NameTables/UserWordCensus.cs`, `Oo/OoDriver.cs`, `Oo/OoNameResolution.cs`
- `docs/rearchitecture/DESIGN-architecture-review.md` (§8.3 (13)), `docs/rearchitecture/DESIGN-listing.md`, `docs/rearchitecture/DESIGN-external-repository.md`, `docs/rearchitecture/DESIGN-backend-abstraction.md`, `docs/OO_DESIGN.md`, `docs/INTRINSICS_DESIGN.md`
- `tests/WiseOwl.Cobol.Tests.Unit/Architecture/OoClassTableDecompositionDriftTests.cs` (`Extracted`), `Architecture/binder-member-readers.json`, `CompileStateDriftTests.cs` (`SessionNotSemantic`), `OoNameResolutionDriftTests.cs` (`Adjudicated`), `UserWordDeclarationDriftTests.cs` (`TheCensus_IsRecordedOnlyByTheDeclarationAndReferenceFunnels`), `Listing/ListingOffDoesNoWorkDriftTests.cs`, `Listing/ReferenceOccurrenceDriftTests.cs`, `Listing/SymbolEntryDriftTests.cs`
- `tests/version-matrix/inventory/` (SR-11.3.3-2, SR-12.3.8.3-6, -9, -16, SR-14.9.49.3-16) and `tests/version-matrix/inventory-2002/` (2002-SR-12.2.7.2-6, -16, 2002-SR-14.8.45.2-16)
