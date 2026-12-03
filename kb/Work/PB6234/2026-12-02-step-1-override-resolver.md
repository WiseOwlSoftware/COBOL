# PB6234: step 1 built: `OverrideResolver` leaves `OoClassTable` (wave 20262278 group A)

This file stands beside the note (CLAUDE.md rule 8); the note's body is unchanged. Status: `half`.

**Done (behavior-neutral):** DESIGN-architecture-review §8.3 has the row the note asked for, (13) `OoClassTable`, with the
five concerns, the target types, the seams and the steps. Step 1 moved the override resolution into the static
`Oo/OverrideResolver.cs`: `ResolveOverrides(OoClassTable, SourceMap, EditionContext)` (the OVERRIDE / FINAL marking over each
class half, §2023:11.7.3 SR3 / SR4 a), the §2023:13.18.42.3 SR4 property-name screen), `MarkRoster`,
`ScreenInheritedPropertyNames` and `NameMethodSlots`. Their text is unchanged except that the table's lists are read through
its own members (`table.Classes`, `table.Interfaces`, `table.ClassDefinitions`, `table.ImplementsClosure`, `table.Names`) and
the source map is passed in, as `OoConformance.ValidateInterfaceInheritance` takes it. `BinderDriver.Bind` calls it at the
same point. `OoClassTableDecompositionDriftTests` pins it: the table declares none of the four, and the resolver is static
and holds no field. Re-sited inventory rows: 6 of 2023 and 6 of 2002 (GAP unchanged); no stored code read names them.

**The next steps, in order** (each its own landing; the design row is their contract):
1. The per-source-element scopes, censuses and `EntryStore` move to the symbol table's group tier (`Binding/NameTables/`),
   so a program-only group reaches them without the OO table (`SymbolTable`'s constructor reads `data.OoClasses?.Entries`
   today, and `BinderDriver.BindUnitData` records a program's census here). `RecordReferenceUse`'s silent false on a
   table no `Build` made goes with it.
2. `RepositorySpecifierAnswers` (`UnansweredClassSpecifier`, `UnansweredInterfaceSpecifier`, `CheckPropertySpecifiers`
   with `_propertySpecifiers`).
3. `ObjectReferenceFacts` (`SetOperand`, `DescribedOperand`, `SetOperands`, `ImplementsClosure`).
4. `OoClassTableBuilder` (`Build`, its local functions, `ScreenInheritsNames`); 54 inventory rows name
   `OoClassTable.cs#Build`, so its batch re-sites them.

**Sites (this step's diff):**
- `src/WiseOwl.Cobol.Compiler/Oo/OoClassTable.cs` (`OoClassTable.ResolveOverrides`, `ScreenInheritedPropertyNames`, `MarkRoster`, `NameMethodSlots`: removed)
- `src/WiseOwl.Cobol.Compiler/Oo/OverrideResolver.cs` (new: `OverrideResolver.ResolveOverrides`, `ScreenInheritedPropertyNames`, `MarkRoster`, `NameMethodSlots`)
- `src/WiseOwl.Cobol.Compiler/Binding/BinderDriver.cs` (`BinderDriver.Bind`)
- doc comments naming the moved members: `Binding/Model/CheckingSlices.cs`, `Binding/Model/NamingConvention.cs`,
  `Binding/Model/OoMethodBinding.cs`, `Binding/Model/OoMethodSymbol.cs`, `Binding/Model/OoStandardClasses.cs`,
  `Binding/OoDataBinder.cs`, `src/WiseOwl.Cobol.Editions/Diagnostics/DiagnosticCatalog.cs`
- `docs/rearchitecture/DESIGN-architecture-review.md` (§8.3 (13)), `docs/OO_DESIGN.md`
- `tests/WiseOwl.Cobol.Tests.Unit/Architecture/OoClassTableDecompositionDriftTests.cs` (new)
- `tests/version-matrix/inventory/` (GR-13.18.42.4-1, -2, -3, GR-9.3.5.3-1, SR-11.3.3-6, SR-13.18.42.3-4) and
  `tests/version-matrix/inventory-2002/` (2002-GR-11.6.3-3, 2002-GR-13.16.40.3-1, -2, 2002-SR-11.6.2-3, -4, 2002-SR-13.16.40.2-4)
