## Entry 4259 — 2026-12-01 19:12 PST — FileRegistry: COMMIT/ROLLBACK moves to its own TransactionCoordinator, one governed READ serves both formats, and four runtime I/O defects are fixed (PB6518, PB6521, PB6522, PB6524, PB6547, PB6549, PB6396, half of PB6543); A positional weighted key order compares bytes through one weight table, and the FileRegistry group's inventory sites follow its moves (PB6552 half, the train RED of 20261201T130543Z)

### FileRegistry: COMMIT/ROLLBACK moves to its own TransactionCoordinator, one governed READ serves both formats, and four runtime I/O defects are fixed (PB6518, PB6521, PB6522, PB6524, PB6547, PB6549, PB6396, half of PB6543)

Wave 20262246 group D finishes the work of group B of wave 20262225, which had stopped with a SPLIT on a stop file.
Its four commits were cherry-picked onto main 7307b87f7a. The last of them, PB6518, conflicted in `FileRegistry.cs` and
`KeyedConnector.cs`: since its base, main had landed PB6525, which renamed the kept-handle give-back to
`FileConnector.GiveBackForRemoval` over `KeyedConnector.KeptGiveBack`, renamed `RemovalGiveBack` to `KeptHandleGiveBack`, and moved
`_fileRemoved` into `FileConnector`. The conflict resolution keeps main's names and carries them into the code PB6518 moved
(the crefs in `TransactionCoordinator`). The build was 0 warnings, 0 errors. `code_read_landing.py --rev HEAD --base origin/main`
answered "no stored code read names code this change moves".

**The mechanisms.**
- **PB6521.** `CloseAll` now collects the failure of the run unit's termination COMMIT under the same collect-every-failure
  rule it applies to each implicit CLOSE (§2023:14.6.11 GR2). Before, a refused release skipped every CLOSE after it.
- **PB6522.** There is one `ForgetConnectorState`, which both `CloseDisplaced` and `CloseAndDrop` call. Before, a displaced
  connector kept its CLOSE WITH LOCK (§2023:14.9.5.4 GR3) and the second activation's OPEN answered 38. The new golden is
  `14.8.26@2002-OPEN-STATEMENT/pb6522_cancel_new_connector_not_locked`, which accepts 2002; at 1985 the status stays 38.
- **PB6547.** `PhysicalFileTable.PreflightNewLock` states the commit-posture exemption from the §2023:12.4.5.9.4 GR7 ceiling.
  `LockRecord` and `RecordLockCeiling` ask it, and the hand copy of the rule in `PreflightReadLock` is deleted. REWRITE WITH LOCK
  under commit control used to meet a ceiling no other statement met.
- **PB6549.** A refused presence publication gives the record byte back. The lock stays in the table only, and the next lock
  asks again. Before, the refused result was discarded, and every record lock of the endpoint was hidden from the other run units.
- **PB6396.** The SET binder comments now describe the code as it is, and the `targetCount` remnant is deleted.
- **PB6543 (half).** The page size is the wire literal 4096, no longer an alias of the RESERVE tunable. `MetaPage.Describes` reads
  its caller's stream, and `WeightedKeyOrder` joined the connectors. `StorePageSizeDriftTests` ratchets Store's remaining IO edges,
  which wait on PB6519.
- **PB6518.** `TransactionCoordinator` holds COMMIT, ROLLBACK, `EndTransactions`, the transaction holders, the retired kept states
  and the owed rollbacks. `FileRegistry` keeps the open-file table and reaches the coordinator through `Transactions`. The row in
  DESIGN-architecture-review §8.3 is amended.
- **PB6524, new in this wave.** One `GovernedRead` now holds the record-lock protocol of both READ formats: release the prior
  locks, the journal check, the peek, the conflict and holdings checks, the ceiling pre-flight, the grant before retrieval, the
  retrieval, the release of an unused grant, and the GR11 post-read actions. A `ReadRetrieval` descriptor supplies the only two
  things the formats differ in: the peek and the retrieval. Before, `ReadSharedInStatement` and `ReadKeyedSharedInStatement` were
  near copies. One `EnterGoverned` scope, the store statement plus the RETRY phrase, replaces the two `using` lines of each of the
  five governed entries.

  The Format-2 READ now passes through steps it skipped before, and each is a no-op for it:
  - the journal check, which answers null for a keyed file;
  - the no-peek ceiling pre-flight, which answers null for a READ that sets no lock;
  - a re-evaluation by `continue` instead of recursion. The recursion's repeated prior-lock release was idempotent.

**Held, with addenda.**
- **PB6523.** One dispatch per verb was made: virtual organization members, the nine switches deleted, the ungoverned public
  family deleted, and the 13 test files moved to the governed entries. That tree passed 297 of the affected tests. The change was
  then taken back out, because `code_read_landing.py` refuses deleting members that five stored 1985 code reads name. The patch is
  in the wave's scratch directory.
- **PB6519.** This change waits on the same 1985 re-read as PB6520.
- **PB6385.** This is the PB4991 citation view, a compiler-wide mechanism of its own that the planner grouped here only by file overlap.

**Tests.**
- Whole Unit project: `Passed! - Failed: 0, Passed: 43664`.
- `generate.py --check`: `=== CONFORMANCE SUITE: GREEN — 11508 test(s)`.
- The PB6522 golden ran in the Conformance trx: `ConformanceSuiteTests_P15.SuiteTest_IsNoWorseThanItsVerdictAllows(edition: "2002", id: "pb6522_cancel_new_connector_not_locked")` Passed.
- Conformance suite tests: `Passed! - Failed: 0, Passed: 20323`.
- semgrep verify: PASS.
- `work.py check`: 5625 work items, all well-formed.

**Self-review.**
- Architecture: one protocol per job. The read formats share one body, and the store statement and RETRY scope are one struct.
  No allocation was added on the READ path: `ReadRetrieval` is a readonly record struct passed by `in`.
- Full code: the order of the protocol's legs is the one §2023:14.9.30.4 GR9 to GR11 states.
- Duplication: `StatementRetryOf` and `RetryScope` are gone.

### A positional weighted key order compares bytes through one weight table, and the FileRegistry group's inventory sites follow its moves (PB6552 half, the train RED of 20261201T130543Z)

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

