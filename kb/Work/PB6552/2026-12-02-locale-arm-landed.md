# PB6552 — the locale arm is landed (wave 20262265 group A)

**Landed.** Both steps the 2026-12-01 addendum named for the LOCALE-BASED arm (§2023:8.8.4.2.11), together:

- **A span-keyed key cache.** `CollationKeyCache.GetKey(ReadOnlySpan<char>)` looks the map up through its alternate lookup,
  so a cached key costs no string; a miss makes the one string the entry keeps. The string `GetKey` goes through the same
  `Lookup`. `CobolCollation.CompareByKeys`, `PrefixShapeOf`, `PrimaryBound` and `ComparePrimary` take spans; only the
  keyed store's key order calls them.
- **A key decoded into a buffer.** `WeightedKeyOrder` decodes a locale key through `CharsOf`, the one-byte decoding its
  positional weights are now built from too (one table, one rule), into a stack buffer (an array past 512 positions).
- **A prepared probe.** `IKeyOrder.Prepare(probe, prefix)` returns the probe in the order's own form, or null for an order
  that compares the bytes as they are (ordinal, and every positional weighted order). The locale order keys the probe once
  through `CobolCollation.ProbeOf`, in the cache of ONE resolution of the sequence, which keeps `CompareByKeys`'s
  one-collator rule for the whole search. `CompositeKeyOrder` and `HoldingsKeyOrder` wrap their part's prepared probe.
  `KeySearch.KeyProbe` asks for it, and `BTree.PathTo`, `BTreeCursor.Position` and the bounded walk `BTreeCursor.Search`
  build one probe per search, not one per level.

**Evidence.** `WeightedKeyOrderLocaleTests` (8 cases, root and cs) checks 2000 random key pairs and their prefixes against
the decoded rule on strings (`CobolCollation.Compare`), every prepared probe against `Compare` and `ComparePrefix`, the
composite and holdings probes against their `Compare`, and 0 bytes allocated over 1000 rounds of comparisons of cached
keys. A mutant that handed the composite's partial-key probe the whole entry (ordinal included) failed it: 2 of 8 failed.
`CollationKeyCacheTests.GetKey_ByCharacters_IsTheSameMap_AndAHitAllocatesNothing` pins the span lookup.
