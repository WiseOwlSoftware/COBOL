# PB6321: the MovedRecordBuilder step landed in wave 20262314 group A; ElementaryMoveConverter owes five 1985 re-reads (measured)

This file stands beside the note (CLAUDE.md rule 8); the note's body gains only a Sites paragraph.

**Done (branch `worktree-wf_26b0b935-cca-1`, report `w20262314a-PB2622-report.md`).** The third target type,
`MovedRecordBuilder` (`CodeGen/Verbs/MovedRecordBuilder.cs`: `RecordValue`, `MovedRecord`, `EditedValue`, `GroupRecord`), left
`MoveEmitter`. Its callers are `CallEmitter` (constructor parameter `records`) and `OoEmitter` (`U.Records`); it reaches the MOVE's
conversion through `MoveEmitter.ConvertSource` and `MoveEmitter.CharacterStore` (now internal). The oracle on the extraction alone:
`=== ARCH-ORACLE: IDENTICAL — 24130 cases (baseline 59a196190241, new 59a196190241-dirty) ===`. The two inventory rows that named
the moved members (GR-14.2.3-9, 2002-GR-14.1.3-9) were re-sited by `record_verdicts` batches (retire and name); no 1985 code read
names them. The DESIGN-architecture-review §8.3 table has a `CodeGen.MoveEmitter` row.

**Not done: `ElementaryMoveConverter`.** The statement emitter keeps its name and file (65 inventory and code-read anchors name
`MoveEmitter.cs`, 40 of them members that stay). The converter would move `ConvertSource`, `AllLiteralNumber`, `CharacterStore`,
`SendersSign`, `RaisingImage`, `SenderContext`, `GroupSenderImage` and `SendingCharacters`. Measured with
`code_location.PinnedTrees(...).member_digest` at each read's pin against main 851e7c8c91:

| member | digest at the pins (acffeb97ab, 1df234fa72, 7a32e1dfd2) | equals main's text |
|---|---|---|
| `ConvertSource` | 45065a8f94 | no |
| `AllLiteralNumber` | c129a56a5e | no |
| `CharacterStore` | 193a05f0ff | yes |

So `code_reads.py resite` can re-point only 1985-GR-VI.5.6.4-1 (CharacterStore alone). The five reads that name `ConvertSource`
or `AllLiteralNumber` (1985-GR-IV.4.3.6-1, -2, -3, 1985-GR-VI.5.6.4-2, 1985-GR-VI.6.17.4-2) are owed a re-read once those members
move, and `code_read_landing.py` refuses the move until a reader and a refuter re-read them (`code_reads.py plan --edition 1985`,
`import --replace`). That needs the read pipeline's two independent agents, which an implementer cannot supply for itself. The
inventory side is mechanical (about 30 rows across `inventory/`, `inventory-2002/` and `inventory-1985/`, one retire-and-name batch per
directory). The converter step should be dispatched with the 1985 re-read of those five rows.
