## Entry 4160 — 2026-11-29 21:57 PST — PB6343: one SharingMode rendering; SharingMode.None fails loudly

**The mechanism.** `SequentialIoEmitter.RuntimeSharing` is the one place a bound SHARING mode becomes a runtime
`FileSharing` member (kb/Work PB714). `EmitSharingRegistration`, which registers a file's SHARING clause and LOCK MODE,
spelled out its own copy of that switch, and the two copies had different defaults. A `SharingMode` member added later
would have registered as the undetermined implementor default (`null`) and opened as ALL OTHER, with no compile error
in either place. `RuntimeSharing`'s discard also turned `SharingMode.None` into ALL OTHER.

**Re-probe.** At dfbb5e33e2 the registration still carried its own NoOther/ReadOnly/AllOther arms (lines 642-649) and
`RuntimeSharing` still ended in `_ => "FileSharing.AllOther"` (line 796). A sweep for `"FileSharing.` found no other
rendering in `src/`. The only other literal is the OPEN facade's filler for a phrase-less open (`shHas` false), which is
not a mapping from a mode.

**The fix.** The registration renders `None` itself as `(FileSharing?)null` (§2023:9.1.15, kb/Work PB322) and sends
every named mode to `RuntimeSharing`. `RuntimeSharing` now lists all three named members and throws
`InvalidOperationException` on anything else. No caller passes `None`: the OPEN phrase binds through
`FileControlBinder.MapSharing`, and the SORT/MERGE implicit opens pass `ReadOnly` or `NoOther`. The emitted text is
therefore unchanged. `python scripts/arch/compare_oracle.py --base dfbb5e33e2` printed
`=== ARCH-ORACLE: IDENTICAL — 23858 cases (baseline dfbb5e33e2ab, new 48f04d1b527e) ===`.

**The drift test.** `SharingModeRenderingDriftTests` (unit, tree sweep) checks three things. `"FileSharing.NoOther"` and
`"FileSharing.ReadOnly"` appear in the compiler only in `SequentialIoEmitter.cs`. Each named mode renders to its own
member. `None` throws.

**Rows.** None. This is a behavior-neutral restructuring (`closes_rows: []`, with a reason).

**Targeted tests.** `dotnet test tests/WiseOwl.Cobol.Tests.Unit --filter "...SharingModeRenderingDriftTests|...TransactionControlTests|...Shar|...Lock"`:
`Passed!  - Failed: 0, Passed: 2832`, including the six new cases. `python scripts/semgrep/verify.py`: PASS, no
rule count up. `python scripts/spec/work.py check`: 5523 work items, all well-formed.

**Self-review.** One mechanism: the registration owns only the `None` arm, and `RuntimeSharing` owns every named mode.
No C# text sits in a bound node. The change adds no allocation; it removes a switch. No second copy of the rule is
left in `src/`.

