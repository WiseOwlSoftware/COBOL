## Entry 4604 — 2026-12-09 20:49 PST — Wave 20262435 A: PB6908 and PB5641 close, and an Int128 integer into a binary64 receiver is nodes (PB6886)

Group A of wave 20262435 was planned as the finish of PB6908 (`status: half`, the USE tiers) onto the comments branch of PB6973
(`comments-no-history-2`, merged first, a fast-forward to 55a1fcb8ec). Re-probing every note on a fresh build changed the group's shape.

**PB6908 closes.** Its landed half (the USE tiers, their three consumers, `__EcDispatch`) is on main through #2528; its open half, `HostEntryEmitter`
with the node-set additions it needed, was filed and landed as kb/Work PB6912. On this tree `UseTierEmitter.cs` writes no `CodeWriter` text and neither
emitter has a member on the hatch ratchet. The note flips to `landed` (`closes_rows: []`, a behaviour-neutral conversion), with an addendum naming PB6912.

**PB5641 closes.** The wave 20262044 C fix stands: `SORT E(2)` over a nested table at `--std 2002` is refused COBOL7369 (§2002:14.8.36.2 SR13). The two
general rows its fourth report added were never adjudicated. Re-probed at `--std 2002`: `DISPLAY E(1)` and `DISPLAY E(1, 2, 1)` under two OCCURS levels are
refused COBOL2097 (§2002:8.4.1.2.2 SR3), an unsubscripted `DISPLAY E` COBOL2270 (SR5), and SR5's exceptions (`SORT E(2, ALL)`, a one-level `SORT F`,
`SEARCH ROW`) compile and run. Batch `w20262435a-pb5641-2002-subscripts` records both CONFORMS with the existing 2002 refusals as witnesses (2002 GAP
2558 to 2556).

**PB6886, one shape.** Wave 20262430 A kept an `Int128` integer sender into a binary64 receiver as text because `Int128`'s explicit operator to `double`
was not a line of the tree's base-library catalogue. The line is added (it was already the CIL catalogue's), and `NumericMove.FloatOf`'s scale-0 arm
converts the integer through it, then the text's explicit identity cast. The probe's printed C# (`F2 = (double)((double)(W));`) and run output are
unchanged; `NumericMoveTests` now holds 17 MOVE statement nodes, the new one printing `F = (double)((double)(WI));`. The conversion oracle over the Move
family printed IDENTICAL for all 24471 cases: no oracle program writes the shape, so the unit test is its witness.

PB6892, PB6895, PB6894 and PB6874 joined the group through shared files and carry no work this wave: each is an open continuation note whose next
shape waits on a renderer its own text names (the arithmetic and intrinsic families, `PlaceTree`'s window places, the family flip).

Targeted tests: `NumericMoveTests`, `RuntimeRefsDriftTests`, `EmitFamiliesDriftTests`: `Passed! - Failed: 0, Passed: 25`.

