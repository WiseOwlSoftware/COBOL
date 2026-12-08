## Entry 4521 — 2026-12-08 09:00 PST — PB6912: the host entry class and its published records are emit-tree nodes

Wave 20262384 group A, plan r2 P2's last step (kb/Work PB6838, PB6912), on worktree-wf_99ceeec3-bcb-1 from 10ff719b92.

**The class (62e3a99fee).** `HostEntryEmitter.EmitEntry` now declares the host entry class as a `TypeDecl` (`StaticClass`). Its
repository attributes, its static profile and fresh-cell fields and its `Cancel` are nodes; the records and `Call` were text runs
(`UnconvertedMembers`) at first. Conversion oracle against 10ff719b92: `CONVERSION`, 9532 of 24444 cases moved, IL and
diagnostics identical.

**The records (5e15fbb1cd, 60f25ae565).** `PublishedRecordEmitter` builds every published record as a `RecordStruct` nested in
the class. Each record's fields, constructor, auto-properties and methods are built with `EmitBuilder`; `readonly` stands where
the text had it (D20). New in the node set:
- `SpanInit`, a span of integral constants, with rule B10. B10 is planted and Roslyn rejects it with CS0029.
- `EmitTypeText.Same` now ignores a nullable annotation, which C# treats as an identity conversion. An array element may carry one.

Two root causes surfaced and were fixed:
- The universal object reference was a `ModuleType("CobolObject")`, a type no module declares. It is now the runtime's `CobolObject`.
- The first oracle run on the records found 2 IL differences (2002/pb576_float_value_occasions, 2023/pb164_float_group_image). The text's `(float)(x)` and `(double)ParseImageFloat(…)` are identity casts, and C# emits `conv.r4`/`conv.r8` for them. The nodes now state them.

Nine ratchet entries of `PublishedRecordEmitter` were pruned. `Call` stays text and is the rest of step 4 (kb/Work PB6912
addendum 2026-12-08-records-as-nodes).

**Tests.**
- Targeted unit tests (HostEntry, PublishedRecord, HostSurface, RepositoryRoundTrip, EmitTree, EmitDeclaration, SwitchExpr, RuntimeRefs, CsNameReservation, RepositoryAttributeNodes, StorageEmitTypes): Passed 336 of 336.
- RepoDrift Unconverted ratchet: Passed 4 of 4.
- `HostEntryShapeDriftTests` changed in three ways:
  - Its text patterns now read the nested records' qualified names, `__fresh.Invoke()` and `RequireCapacity<T>`.
  - `EmitTreeLoweringTests` now expects the class's attribute line.
  - Cancel's single statement is read from its block body.

**Re-recorded** (DESIGN-test-build-ci section 3.3, behaviour-neutral after the conversion oracle proved the IL identical): the 14 emitted C# snapshots `tests/WiseOwl.Cobol.Tests.Characterization/Snapshots/char_{arithmetic,call,conditionals,group_move,initialize,intrinsics,move_basic,occurs,perform,redefines,renames,seq_file,string_ops}.85.g.cs.txt` and `char_typedef.2002.g.cs.txt`: the host entry class prints as its node (no doc comments, a block-bodied `Cancel`, the currency character as itself).

