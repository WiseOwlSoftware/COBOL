# PB6234: landed. The group tier (`SourceElementScopes`), `RepositorySpecifierAnswers` and `OoClassTableBuilder` leave `OoClassTable` (wave 20262280 group A)

This file stands beside the note (CLAUDE.md rule 8); the note's body is unchanged. Status: `landed` (every step of design
§8.3 (13) is built; `closes_rows: []`, a behavior-neutral restructuring).

**Done (behavior-neutral; `compare_oracle.py` IDENTICAL, 24069 cases, baseline 4649b839444e, at 6e899aa77a and at 64248c6d04):**
steps 1, 2 and 4 of `2026-12-02-step-1-override-resolver.md`'s list (step 3, `ObjectReferenceFacts`, landed with the predecessor).
- The group tier: `Binding/SourceElementScopes.cs` owns the group `EntryStore` (`Entries`), the memoized §2023:8.4.6.4
  REPOSITORY scopes (`RepositoryScopeFor`), the §2023:8.3.2.2 censuses (`CensusOf(site)`, `CensusOf(method)`), the reference
  recorder (`RecordReferenceUse`, COBOL2692) and `SourceElementOf`. `BinderDriver.CollectUnits` makes it BEFORE the class table
  and hands it to `OoClassTableBuilder.Build`; the session carries it (`BindSession.Elements`) and seeds it into every binder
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

- `Oo/OoClassTableBuilder.cs`, static, owns the pass-1 `Build` (its local functions included) and `ScreenInheritsNames`; it makes
  the table through its internal constructor and appends through `AddClass`, `AddInterface` and `AddParameterized`, and the
  table's fields are `readonly`. `OoClassTable` (1,153 lines at b841e50e51) is 205 lines: the group lists, the name tier, the
  importer, BASE, `MethodDefinedBy` and the §2023:11.6.3 SR5 inherited-prototype choice. 36 rows of 2023 and 6 of 2002 re-sited
  (`OoClassTable.cs#Build` → `OoClassTableBuilder.cs#Build`), and the prose of 9 rows of 2023 that named it restated
  (GR-9.3.6-L4.1, -L4.2, -L4.3, SR-11.7.3-3, -8, GR-11.7.4-2, -3, SR-11.8.3-1, GR-11.8.4-1).
- `OoClassTableDecompositionDriftTests` pins all five extracted types; the static ones hold no field.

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
- `src/WiseOwl.Cobol.Compiler/Oo/OoClassTableBuilder.cs` (whole: a new file, `Build` and `ScreenInheritsNames` from OoClassTable)
- `src/WiseOwl.Cobol.Compiler/Oo/OoClassTable.cs` (`OoClassTable.OoClassTable`, `AddClass`, `AddInterface`, `AddParameterized`, `Skeletons`)
- doc comments naming the builder: `Binding/Model/OoClassSymbol.cs`, `Binding/NameTables/PreBindConstants.cs`, `Binding/SourceMap.cs`, `Oo/OoExpansion.cs`, `Oo/OverrideResolver.cs`, `Validation/EndMarkerPass.cs`, `src/WiseOwl.Cobol.Editions/Diagnostics/DiagnosticCatalog.cs`
- `tests/WiseOwl.Cobol.Tests.Unit/MethodHeaderBuilderDriftTests.cs` (`Home`), `MethodRosterLookupDriftTests.cs`, `EndMarkerRuleDriftTests.cs`, `OoClassTablePositionTests.cs` (doc comments); `docs/OO_SLICE_BRIEFS.md`
- `tests/version-matrix/inventory/` and `inventory-2002/`: the 42 rows whose code-location named `OoClassTable.cs#Build` and the 9 whose prose did
