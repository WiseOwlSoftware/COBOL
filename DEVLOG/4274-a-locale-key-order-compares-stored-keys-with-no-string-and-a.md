## Entry 4274 — 2026-12-02 07:21 PST — A locale key order compares stored keys with no string, and a search keys its probe once

Wave 20262265 group A carried four PB1754 notes: PB6543, PB6552, PB6519 and PB6523. One of them landed: PB6552's open half.
The other three are blocked by work on other branches or in other lanes.

**PB6552, the locale arm (landed).** The positional arm of `WeightedKeyOrder` already compared keys through a byte-weight
table. The 2026-12-01 half left the locale-based arm (§2023:8.8.4.2.11) still decoding both keys to strings on every
comparison, so it could look them up in the string-keyed `CollationKeyCache`. Re-probed: `Compare` called `Native` twice,
which is `Medium.GetString` plus `FromChannel`, two strings per comparison. `MarksOf`, `BoundOf` and `CompareBound` did the
same, the last once per entry of the bounded partial-key walk. Fix:
- `CollationKeyCache.GetKey(ReadOnlySpan<char>)` looks the map up through its alternate lookup. A hit allocates nothing.
  The string `GetKey` shares the one `Lookup`.
- `CobolCollation`'s key-order members (`CompareByKeys`, `PrefixShapeOf`, `PrimaryBound`, `ComparePrimary`) take spans.
  `ProbeOf` (a `CollationProbe`) keys an operand once in one resolution's cache.
- `WeightedKeyOrder` decodes through `CharsOf`, the one-byte table its positional weights are now built from, into a
  stack buffer.
- `IKeyOrder.Prepare` gives a search its probe in the order's own form, or null where the bytes compare as they are.
  Composite and holdings orders wrap their part's probe. `BTree.PathTo`, `BTreeCursor.Position` and `BTreeCursor.Search`
  build one probe per search instead of one per tree level.

The order is unchanged. `WeightedKeyOrderLocaleTests` (new, 8 cases) checks the order against the decoded rule on strings,
checks every prepared probe against `Compare`, and measures 0 bytes allocated over 1000 rounds of comparisons of cached keys.
Self-review found a bug in the composite's partial-key probe: it handed the key part's probe the whole entry, ordinal
included. `LocalePartialStartTests` caught it (1 failure), and it is fixed. The new test failed on a mutant that put the bug
back (2 of 8 failed). `scripts/semgrep/verify.py` found a second problem: it could no longer read `WeightedKeyOrder.cs`
at all, and it lost most of `KeyOrders.cs`, `Transactions.cs` and `LocaleCollation.cs`. The cause was that each new nested
probe class had a primary constructor and a base type, which semgrep's C# grammar does not read, and five stack buffers on
top of that. Each probe class now declares its constructor. The asks made once per search or per insert (`Prepare`,
`BoundOf`, `MarksOf`) decode into an array. Afterwards the files' unread spans are the base's again and verify PASSES. The
`compare_oracle.py` output was `=== ARCH-ORACLE: IDENTICAL — 24064 cases`, which is expected for a runtime-only change.
DESIGN-runtime-library 2.2.1.4 and the cache's README describe the new shape.

**Blocked, with addenda.** PB6543's last Store edge (`HostFile.IsFileSizeLimit`) and PB6519's Host move both rewrite the
files of the SPLIT PB6520 branch `worktree-wf_57dff069-506-1`, whose finisher is planned, so they follow it. A move of a
namespace is a pure move and can be re-sited (PB6614). PB6523 deletes members that five stored 1985 reads name, so it still
owes their re-read.

Targeted tests: unit filter (Store, Collation, Locale, Indexed, Keyed, Sort, the two drift tests) `Passed! - Failed: 0,
Passed: 1623`; conformance subset (IX, locale, collation, indexed) `Passed! - Failed: 0, Passed: 3232`.

Wave 20262267 group A carried the branch onto main 8709e18e41 by cherry-picking its two commits, which applied cleanly. On
that tree the solution built 0/0. The targeted unit filter (Store, Collation, Locale, Indexed, Keyed, Sort,
StorePageSize) ran `Passed! - Failed: 0, Passed: 6757`, and the conformance subset ran `Passed! - Failed: 0, Passed: 3232`.
The three other notes were re-probed there and are unchanged. PB6520 is still open, so `HandlePageMedium` still calls
`HostFile.IsFileSizeLimit`. The five stored 1985 reads that PB6523 would delete members from are still in
`tests/version-matrix/code-reads-1985/`.

