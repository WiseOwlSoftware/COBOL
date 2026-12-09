## Entry 4104 — 2026-11-28 11:47 PST — The statement binder binds a pc space once and reads an edition gate once

Two R2 duplication findings of the PB1754 architecture review on `StatementBinder` (pair bound-tree-3--duplication), fixed
as behavior-neutral restructurings.

**PB6225: one per-pc bind of a pc space.** `Bind` (a program unit) and `BindMethodRoster` (a class's methods) each wrote the
per-pc loop (scoped bind position, sentence bind, `BoundParagraph`), the Format-3 handler append above the space and
`DecideBoundRangeRules`. The copies had already drifted: only the program path set the debugging-section flag and kept the
paragraph's last-statement line. Re-read on the base tree: both differences present. Both entry points now call one private
`BindPcSpace(enterMethod)`. The roster passes its method overlay (the method's RAISING load and its OPTIONS push, returned as
the scope the pass disposes after the pc) and keeps only roster registration and `StampMethodHandlerSlices`. The two
differences go away without changing output: a class dispatch clears `DebugActive`, so the line is never read, and no class
pc is a debugging section.

**PB6231: one mechanism for a statement edition gate.** ENTER was the one statement whose gate (`enter-removed-2002`) the
binder asked itself. VALIDATE, SEND and RECEIVE are gated in the version-conformance pass, and the binder worked out the same
verdict again through `IsAvailable` so it could stay quiet. Re-probe at --std 85/2002/2023: COBOL7240 at 85 and COBOL0902
from 2002, reported at bind time. The gate is now `VersionConformancePass.ParseArm.VisitEnterStatement`, which fires on
recognition like ALTER. The binder reads every construct gate through `StatementBinder.GateRefuses` (`GateErrorCodeAt`, the
verdict `Check` reports), used by `BindIntroducedAt`, `NamesGatedMessageTag` and `BindEnter`. `BindEnter` binds the no-op
where the gate's report is an error and otherwise refuses with COBOL7240 (at 85 and under `--permissive`). For the three
introduction rows the read and the old `!IsAvailable` agree at every edition. Comments that named the wrong gate are fixed:
the ENTER arm, the grammar's "EditionValidator", the `GateErrorCodeAt` doc and the docs/conformance/3.7.1 ENTER row. The new
`StatementGateReadDriftTests` holds the boundary: the binder makes no registry call except that read, and the pass reports
every construct the binder reads. The re-probe after the change shows the one visible change the note asked for: from 2002
the ENTER COBOL0902 now comes in the pass's order, after the bind diagnostics, at the same position and with the same text.

No inventory row (both notes list none); no diagnostic code allocated (COBOL8251-COBOL8253 returned).

