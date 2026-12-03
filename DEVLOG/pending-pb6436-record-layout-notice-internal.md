## PB6436: RecordLayoutNotice leaves the runtime's public surface

**Mechanism.** `WiseOwl.Cobol.Runtime.IO.RecordLayoutNotice` was a public static class of the shipped runtime, with a
public `ResetForTests` whose only caller is `RecordLayoutNoticeTests` and a public `CheckFixedLengthFile` whose only
product caller is `SequentialConnector` (R2 finding runtime-io-3--architecture--f1#6, census R0-0140,
DESIGN-architecture-review §8.7 test-only rule (b)).

**Re-probe.** On main d7fc6cf60f the class and both members were `public` and listed in `PublicAPI.Shipped.txt`
(lines 1592, 3415, 3416).

**Fix.** The type and both members are `internal`. The runtime's `InternalsVisibleTo` already admits
`WiseOwl.Cobol.Tests.Unit`, so no test changed. `PublicAPI.Unshipped.txt` records the three `*REMOVED*` entries.
The predecessor (wave 20262203 C) made the change and was interrupted before its gate; this finisher cherry-picked
it onto main together with the PB5674 branch it continues, and built and tested it.

**Not done.** The note's longer-term Target, which routes the notice through the run unit's diagnostic output and
holds the once-per-path latch on the run unit, changes observable stderr when one process hosts two run units. That
is PB2756's open question and stays a fix-lane lead. A behavior change is never part of a move-and-rename wave (PB2119).

**Neutrality.** The emitted C# cannot change, because no compiler code was touched. The `compare_oracle.py` run
against the merge commit is quoted in the wave report. The build reports 0 warnings and 0 errors.

**Tests.** `dotnet test` filtered to RecordLayoutNotice, FixedFileAttributeFormat, RunUnitStateDrift,
ProcessGlobalCollectionDrift, ProcessStateOwnerDrift and ReportFileRegistrationEmitter: Passed 73/73. The PB5674
goldens on the merged tree: Passed 3/3.

**Self-review.** Architecture: one owner of the notice, now internal. Code: every caller is in the runtime or the
unit tests. Performance: no change. Duplication: none.
