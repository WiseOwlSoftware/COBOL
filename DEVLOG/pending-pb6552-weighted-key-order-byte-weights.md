## A positional weighted key order compares bytes through one weight table, and the FileRegistry group's inventory sites follow its moves (PB6552 half, the train RED of 20261201T130543Z)

Wave 20262252 group A finishes wave 20262246 group D, whose branch (`worktree-wf_31376f43-8da-4`, head 394ca445d0) went RED in
train 20261201T130543Z. Its seven commits were cherry-picked onto main a99ded3b95; the one conflict, PB6552's `**Sites:**`
paragraph, now names `IO/WeightedKeyOrder.cs` (PB6543's move) and `Store/KeySearch.cs` (PB6545's move, already on main).

**The train RED, at its root.** The train's RepoDrift leg failed `SpecTraceabilityInventoryDriftTests.EveryCodeLocation_ResolvesInTheTree`:
37 code-locations over 16 inventory rows still named `FileRegistry.cs#CommitSequential`, `#RollbackSequential`, `#CommitKeyed`,
`#RollbackKeyed` and `#Rollback`, which PB6518 moved into `TransactionCoordinator`, and `Store/KeyOrders.cs#WeightedKeyOrder`,
which PB6543 moved to `IO/WeightedKeyOrder.cs`. Re-probe on this tree: the same 37, `Failed: 1`. The predecessor's targeted runs
covered Unit and Conformance but not that RepoDrift test, and `gate.py --audits-only` does not run it. A `record_verdicts` batch
(`w20262252a-pb6518-pb6543-resite`, 16 records) re-sites each one with a retirement that says why (rows changed 16, +37 added,
37 retired, GAP 0 → 0); the inventory tests then pass, `Passed: 22`.

**PB6552 (half).** `WeightedKeyOrder.Compare` and `ComparePrefix` decoded both keys to strings on every comparison: two strings
per comparison, about 48 per depth-3 lookup on an indexed file with a CODE-SET or a COLLATING SEQUENCE. The channel is one byte
per position and the decoding maps each byte by itself. So under native ordinal or a standard-comparison sequence
(§2023:8.8.4.2.7 GR1) the order is the order of per-byte weights. The order now builds one 256-entry table at construction from
`FileCharacterSet.FromChannel` and `CobolCollation.Weight`, and compares the spans through it. After the common positions a
shorter key is below a longer one under ordinal, and compares as padded with spaces under a declared sequence (GR2), as
`LiteralPhraseCollation.Compare` does. The locale-based arm still decodes, because its key cache is keyed by string; the
addendum names the two steps it needs (a prepared probe through `IKeyOrder`, and a span-keyed lookup in `CollationKeyCache`).
`WeightedKeyOrderPositionalTests` checks the table against the decoded rule on 4000 random pairs per order, plus their
prefixes, and measures zero bytes allocated over 2000 comparisons. DESIGN-runtime-library 2.2.1.4 says so.

**Not made here, still held:** PB6523 and PB6519 (each deletes or moves members that stored 1985 code reads name, so the 1985
re-read lane goes first), and PB6385 (the compiler-wide citation view of PB4991; a wave of its own). Their addenda say so.

**Replayed by w20262256b onto main 5c6064908b.** Train 20261201T184213Z went RED with this branch as its only member. Both reds were host-load non-observations already filed, not this code: `ListingCliTests.ToStandardOutput_TheListingIsUtf8` read `stdout.bin` while a child still held it (PB6640, PB6616), and `AnalyzerBuildsOnceDriftTests` timed out on a Release build of the runtime at 95-98 % host load (PB6641). The 10 commits cherry-picked clean. Targeted runs on the replay: Unit (Store, KeyOrder, Indexed, Commit, Rollback, Lock, FileRegistry, Transaction, SetBinder, Sharing) `Passed: 8822`; RepoDrift without the analyzer-once test `Passed: 268`; Conformance (`pb6522`, `14.8.26@2002`, COMMIT, ROLLBACK) `Passed: 112`.
