# PB6999: the discard guard reads the syntax (review R1-1 and R2-1 of train 20261211T051346Z, fixed by wave 20262461 B, 2026-12-11)

This file stands beside the note (CLAUDE.md rule 8). The note's status does not change.

- **The lead.** `RecordAreaStoreTests.NoCallerDiscardsTheStatementAPrimitiveReturns`, the one guard against a dropped `EmitImageInto` or `EmitStoreFileStatus`
  result (C# does not warn on a discarded return value), matched a discarded call with a line regex: only at the start of a line or after `else`. It missed the two
  shapes the lowering itself used for these primitives before this change: a one-line `if (…) io.EmitImageInto(…);` and a void `=> seqIo.EmitImageInto(…);`.
- **Fixed.** The scan parses each lowering file (`CSharpSyntaxTree`) and refuses an invocation of either primitive that is an expression statement (bare, or the one
  statement of an `if`, `else` or loop) or the arrow body of a `void` method or local function. `TheDiscardScan_SeesEachDiscardingShape` plants the two shapes the
  review named, a bare statement, and two kept results (an `EmitStmt` arrow body and an argument of `w.Node`). The real scan still finds the callers (29 or more) and
  no offender.

**Sites:** `tests/WiseOwl.Cobol.Tests.Unit/Lowering/Tree/RecordAreaStoreTests.cs` (`NoCallerDiscardsTheStatementAPrimitiveReturns`, `Discards`, `IsVoid`,
`TheDiscardScan_SeesEachDiscardingShape`).
