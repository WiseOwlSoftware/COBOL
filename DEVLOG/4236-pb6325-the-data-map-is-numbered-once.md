## Entry 4236 — 2026-12-01 09:04 PST — PB6325: the data map is numbered once

**Mechanism.** `DataMapBuilder.ItemIds` numbered the data map's entries by name class (Data, Condition, Index, Constant, Report,
CommunicationDescription, TypeName, CapacityRegister) while `DataMapBuilder.Build` gave each listed item `items.Count + 1` by
attribute record (data, condition, index, constant, report, cd attributes); every link inside an item read `ItemIds`, and
`ListingBuilder.Build` computed `ItemIds` a second time for the cross-reference. The two agreed only because `SymbolTableFinish`
pairs those classes with those records; a class paired differently would shift every later Id against its own links.

**Re-probe.** The two predicates select the same entries on the current tree (TypeName and CapacityRegister entries carry
`DataAttributes`; a report group description entry is entered as NameClass.Data), so the finding is the duplication, not a wrong
listing today.

**Fix shape.** One membership rule, `DataMapBuilder.Listed` (the attribute record `Build` switches on), numbers the map once
(`ItemIds`, now private). `Build` gives each item `itemIds[entry.Id]` as its Id (a listed record with no number throws instead
of shifting) and returns the numbering with the map as `DataMapBuilder.DataMap`; `ListingBuilder` passes `dataMap?.ItemIds` to
`CrossReferenceBuilder.Build` and `dataMap?.Map` to the document. DESIGN-listing.md section 6.6 gains "The data map is numbered
once".

**Tests.** New drift test `ListingDataMapTests.TheDataMapsIds_AreTheNumberingTheCrossReferenceLinks`: the ids are 1..n, and
every cross-reference `DataItem` link lands on the item of its own name and definition line, every named item linked once (a
file record, a constant, a group, a table, an index-name, a condition-name, REDEFINES, RENAMES, a nested program's item, a
CAPACITY register). Behavior neutrality: `compare_oracle.py --no-build` printed `=== ARCH-ORACLE: IDENTICAL — 24062 cases`.
Targeted: Conformance listing filter `Passed! - Failed: 0, Passed: 101`; Unit listing filter `Passed! - Failed: 0, Passed: 1098`.

**Rows.** None (behavior-neutral restructuring; `closes_rows: []` with its reason).

**Self-review.** Architecture: one predicate, one numbering, one caller path. Performance: the extra `ItemIds` pass per listing
is gone. Duplication: the NameClass list is no longer written in the listing. The `Id()` local function captures the loop entry
without a delegate allocation.

