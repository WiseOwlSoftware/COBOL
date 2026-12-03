## The FLAG ON/OFF fold and the flag warning are each written once

kb/Work PB2737 (an R2 duplication finding of the PB1754 architecture review). Whether a migration-flagging option is ON at a
site, and the warning a flagged construct then draws, were each written twice. The conditional-compilation stage kept its own
`FlagScanState`, a dictionary of the options with its own ALL fan-out and PUSH/POP carrier, and its own `DirectiveDiag.FlagWarn`.
The compiler's `FlagState.IsOnAt` and `FlagConformancePass.Flag` held the other copies. The stage's copy of the warning had
already drifted: it built no construct id and no citation.

Re-probe on this tree: a FLAG-14 ALL ON program with a DEFINE `1 + 2`, an `>>EVALUATE` with WHEN and WHEN OTHER, and a
PUSH FLAG-14 / FLAG-14 OFF / POP FLAG-14 bracket warned at lines 2, 3 and 13 and not inside the bracket. The output is the
same after the change.

Fix shape:
- `FlagState` moved from `WiseOwl.Cobol.Compiler/Binding` to `WiseOwl.Cobol.Frontend/Preprocessor`, beside `FlagEvent`. It
  owns the one fold. The last toggle in effect before the site that `FlagEvent.Affects` the option decides. A toggle affects
  an option of its own directive when it names the option or selects ALL. With no such toggle the option is OFF
  (§2023:7.3.15.4 GR5). The fold is `DirectiveTimeline.TryLastInEffectBefore`.
- `FlagState.Scan` is the stage's running form. It keeps the toggles read so far in encounter order and asks the same fold.
  Its per-directive PUSH/POP carrier saves a count and drops the later toggles on restore (§2023:7.3.22.4 GR1,
  §2023:7.3.20.4 GR1).
- `FlagOptions.Warning(option, where)` builds the warning (code, construct id, message, citation). `FlagConformancePass.Flag`
  reports it through its sink. The stage reports it through `BagSink` (`DirectiveDiag.FlagWarning`). `FlagScanState`,
  `DirectiveDiag.FlagWarn` and the public `FlagDirectiveLine.WarningCode` and `ConstructId` are deleted.
- `tests/WiseOwl.Cobol.Tests.Unit/FlagFoldDriftTests.cs` pins it. Only the four producer, carrier and fold files name
  `FlagEvent`, and only `FlagOptions.Warning` reads the four flag-warning descriptors. The test also checks the running
  fold (the default, the fan-out, the last toggle, a POP of one directive leaving the other alone) and the warning's shape.

Behaviour-neutral: `=== ARCH-ORACLE: IDENTICAL — 23502 cases (baseline 00712111ce27, new c89c10f15c09-dirty) ===`. Both sinks
render code, message and flag only, so the construct id and citation the stage's warning now carries do not show.
Inventory: `record_verdicts` re-pointed the rows that named the moved and deleted members. 2023: 8 rows, 10 witnesses
re-sited, GAP 1 → 1. 2002: 1 row, GAP 1148 → 1148. Design: `DESIGN-flag-directives.md` D3/D4 and `DESIGN-cc-in-copy.md`.

The branch also carries wave 20262150 group H's PB5674 (SET index outside the table at 2002), merged unchanged.
