## PB6659, PB6685: the storage children of a group are one property, and the standard-data layout reads the one offset walk

Two behaviour-neutral unifications of the data model's layout rules (PB1754 review, process-only).

**PB6659: "the children that occupy storage" was a lambda written about forty times.** Re-probed at 9c538e5688: `grep` for a
`Children` query or loop filtered by the REDEFINES clause found the filter in 20 queries across `DataBinder.Ptr`, `DataItem`,
`FileModel`, `ItemCategory`, `ItemLength`, `Place`, `TierCIsland`, `IntrinsicBinder`, `BitImageCodec`, `GroupImageCodec`,
`ImageInitializer`, `PublishedRecordEmitter` and `StrongGroupComparison`, plus `foreach … continue` copies in `RecordLayout`
(`OverStorageChildren`), `BitLayout` and `VariableLengthCompatibility`. All but one read `RedefinesTargetName`; `ItemLength.PartsOf`
read `RedefinesTarget`. The two differ only before the REDEFINES pass links the target, because an unresolved REDEFINES is demoted
by clearing the name (PB93). The fix is `DataItem.StorageChildren`, decided on the written clause (§2023:13.18.44.4 GR1: a redefiner
overlays its target and adds no storage), and every one of those sites reads it. `StrongGroupComparison`'s private
`StorageChildren(group)` had extra filters for level-66 entries and anything that is neither a group nor an elementary item, so
it is renamed `ComparedChildren` to avoid a second meaning for the name. The sites that stay on `Children` walk by index and look
past the redefiners that follow an entry (`RecordLayout.ExactExtent`'s overlay maximum and `BitLayout`'s run tail). One query
filters the entries after a sibling (`OdoResolvePass`'s §2023:13.18.38.3 SR22 test), which is not a filter over a group's children,
so it stays as well. `StorageChildrenDriftTests` covers the behaviour (a written redefiner is no storage child whether or not it is
linked, and a demoted one is a storage child) and the structure (no compiler source filters `Children` by the clause in a query or
a skipping `foreach`). Its regexes have fire tests and one quiet control.

**PB6685: `ItemLength.PartsOf` kept a third offset walk.** Re-probed: `PartsOf` advanced a local `offset` by each storage child's
`OccupiedBytes`, which is the sibling sum that PB6667 removed from the RENAMES tiler. `RecordLayout` now has
`OffsetsInGroupWithEveryIndexOne(group)`, the one `WalkEveryIndexOne` rooted at a group. `OffsetsInRootWithEveryIndexOne(record)`
calls it after its root check. `StandardLayout` walks once and places each part at its walk offset minus its enclosing group's.
The two bases agree for every program that compiles: the walk advances by `ExactPhysicalAdvance`, which differs from
`OccupiedBytes` only at a Tier-B class wider than its target, and §2023:13.18.44.3 SR8 forbids a redefiner larger than its target
below level 1. `RecordOffsetWalkDriftTests` gains a behaviour test (the standard-data parts sit at the walk's offsets: a redefiner
is no part, and a table's members are measured within its first occurrence) and a structure arm (no source outside `RecordLayout`
advances a running offset by `OccupiedBytes`). `DESIGN-data-model.md` §2.6 names both members.

**Self-review.** Architecture: one property and one walk, no forwarder, and every caller changed. Code: the cited GR1 is the rule
the property applies. Performance: the property is an iterator, the same per-call allocation as the `Where` it replaces;
`StandardLayout` walks the group once instead of recursing with its own sum. Duplication: the second meaning of
`StorageChildren` in `StrongGroupComparison` is renamed.

**Verdicts.** Targeted unit tests (StorageChildren, RecordOffsetWalk, PhysicalAdvance, SizeArithmetic, StandardDataFormat,
RecordSizeModel, DescriptionCopyCompleteness, GroupKind and the DataItem reflection drift tests):
`Passed!  - Failed:     0, Passed:    91`. Neutrality: `python scripts/arch/compare_oracle.py --base 9c538e5688` printed
`=== ARCH-ORACLE: IDENTICAL — 24065 cases (baseline 9c538e5688a5, new 976596e8b1c8-dirty) ===`. `python scripts/semgrep/verify.py`:
`PASS`, with no rule's count changed.
