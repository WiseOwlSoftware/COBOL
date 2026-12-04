## Entry 4366 — 2026-12-04 14:31 PST — PB6234 landed: OoClassTable keeps the group lists; the group tier, the specifier answers and the pass-1 build are types of their own

Wave 20262280 group A finished the decomposition DESIGN-architecture-review §8.3 (13) designed for `OoClassTable`, which the
predecessor (wave 20262278 A) began with `OverrideResolver` and `ObjectReferenceFacts`. Three steps, each behavior-neutral.

**The group tier.** The per-source-element working state of every source element, programs included, sat on the OO table: the
group `EntryStore`, the memoized §2023:8.4.6.4 REPOSITORY scopes, the §2023:8.3.2.2 censuses and the reference recorder that
reports COBOL2692. A program-only group reached its entry store through the OO table (`data.OoClasses?.Entries`), and a table no
`Build` made answered `RecordReferenceUse` false, silently. Re-measured at 4649b83944: unchanged. Now `Binding/SourceElementScopes`
owns them; `BinderDriver.CollectUnits` makes it before the class table, the bind session carries it and seeds it into every binder
(`DataBinder.Elements`), and the table answers the one OO question it has, which method symbol a method definition declares, through
`MethodDefinedBy`, registered once by its constructor. The design row put the tier in `Binding/NameTables/`; the first test run said
no: `NameTablesReportNothingDriftTests` refuses any member of that namespace that holds an `EditionContext` or reports, and the
recorder reports COBOL2692. The tier is in `Binding/`, and the design row says why.

**The specifier answers.** §2023:12.3.8.3 SR6, SR9 and SR16 (`UnansweredClassSpecifier`, `UnansweredInterfaceSpecifier`,
`DeferPropertySpecifier`, `CheckPropertySpecifiers`) and their state moved to `Oo/RepositorySpecifierAnswers`, constructed over the
table and the tier, one per bind session.

**The builder.** `Build`, its local functions and `ScreenInheritsNames` moved to the static `Oo/OoClassTableBuilder`, which makes
the table through an internal constructor and appends through `AddClass`, `AddInterface` and `AddParameterized`; the table's fields
are now `readonly`. `OoClassTable` went from 1,153 lines (b841e50e51) to 205.

**Rows.** Re-sited by `record_verdicts` batches, GAP unchanged (2023 0 → 0, 2002 1025 → 1025): 5 + 3 rows for the tier and the
answers, 36 + 6 for the builder, and the prose of 9 rows of 2023 that still named `OoClassTable.cs#Build`
(`EveryNotesLocation_ResolvesInTheTree` found them). PB6234 → landed, `closes_rows: []`.

**Self-review.** Architecture: each type has one concern; the tier depends on the table only through a registered delegate, so a
program reaches it without the OO table; no member forwards. Full code: every moved body is the old text, with `table.` reads
where it reached private state; the tier's constructor does the `RecordReferences` the build did first. Performance: no new
allocation on a hot path (one delegate per compilation). Duplication: none added; the drift tests that pinned the old file
(census funnels, specifier readers, method-header builder, binder-member readers, compile-state members) follow the moved members.

**Verdicts.** `compare_oracle.py`: IDENTICAL, 24069 cases, at 6e899aa77a and at 64248c6d04 (baseline 4649b839444e).
Unit `Passed! - Failed: 0, Passed: 44111`; RepoDrift `Passed! - Failed: 0, Passed: 273` before the prose batch, and the inventory
drift class `Passed! - Failed: 0, Passed: 22` after it.

