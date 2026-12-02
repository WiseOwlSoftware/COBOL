## PB6667: the RENAMES tiler reads RecordLayout's one offset walk

**Mechanism.** `ResolveRedefinesPass.Run` placed a level-66 `RENAMES data-name-2 THROUGH data-name-3` window with a local
`Offset(DataItem)` that summed the `OccupiedBytes` of the non-redefining siblings before an item, beside
`RecordLayout.OffsetInRootWithEveryIndexOne`, the walk the key windows, SR20 and the emitter read, which advances by
`ExactPhysicalAdvance`. Its own comment claimed it used "the ONE recursive storage function". Re-probe on f6c9b6da28: the local
walk was at ResolveRedefinesPass.cs:169-180, the only match in the compiler for a `foreach` over a parent's `Children` that
stops at the item being placed.

**Fix.** `RecordLayout`'s walk is now the private `WalkEveryIndexOne(record, visit)`. `OffsetInRootWithEveryIndexOne(item)`
asks it for one item, and the new `OffsetsInRootWithEveryIndexOne(record)` asks it for every item of a record in one pass. The
tiler places every leaf of a record, so asking the one-item walk per leaf would make it quadratic. The window, its
§2023:13.18.45.3 SR11 extents and the greedy tiling (PB96, PB986, PB2466) moved into a new type,
`Binding/Passes/RenamesWindowTiler.cs`, which reads only those offsets. `Run` keeps the diagnostics and calls the tiler. The
220-line body with six local functions is now a call. DESIGN-data-model §2.6 names the one walk and its two entry points.

**Neutrality.** The two walks agree for every item until `ClassifyRedefinesClassesPass` gives an item a class, and this pass
runs before it. `python scripts/arch/compare_oracle.py`: `=== ARCH-ORACLE: IDENTICAL — 24064 cases (baseline f6c9b6da28f7,
new b340679681b0-dirty) ===`.

**Tests.** `RecordOffsetWalkDriftTests` (new): the whole-record answer equals the one-item answer for every item of a record with
a redefiner and a table; a subordinate item is refused; no compiler source but `RecordLayout.cs` sums an item's earlier siblings
into an offset (the regex matches the deleted walk). Unit filter: `Passed! - Failed: 0, Passed: 90`. Conformance filter (the
RENAMES suite cases, NC252A, ThroughAliasGroupItemTests, RedefinesTargetTests, TypedefResidueTests, DataClauseEditionTests):
`Passed! - Failed: 0, Passed: 203`.

**Self-review.** Architecture: one walk, two entry points; the tiler holds no layout rule. Performance: the tiler takes one
dictionary per record with a THROUGH alias, where it used to re-walk the siblings for each leaf. Duplication: the sibling-sum
sweep found only the deleted walk. `ItemLength.PartsOf` sums its children's `OccupiedBytes` group-relative for the standard-data
layout, a second placement left as a lead.
