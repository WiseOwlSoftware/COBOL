## 2026-11-30 - review finding R1-4 of train 20261129T021542Z, fixed (wave 20262216 group A)

The predicate this note landed counted the procedure division header's phrases (usingClause, returningClause, raisingClause of
the procedureDivision rule) as clause boundaries, so `>>PUSH ALL` written between USING and RETURNING drew no COBOL2344. The header is
in the procedure division and is no statement, so the position is between no two statements (§2023:7.3.22.3 SR3, §2023:7.3.15.3 SR1).
`DirectivePlacementPass.IsContainer` now treats no `...Clause` rule under the procedure division as a boundary, and
`InnermostContainer` answers the procedure division itself for a gap before the header's period ("inside the procedure division
header"); the gap after the period, before the first statement, stays admitted.
`PushPopAllPlacementTests.ProcedureDivisionHeader_IsNoStatementBoundary` (3 cases) pins it.

**Sites:** `src/WiseOwl.Cobol.Compiler/Validation/DirectivePlacementPass.cs` (`IsContainer`, `InnermostContainer`, `DescribeContainer`),
`tests/WiseOwl.Cobol.Tests.Unit/PushPopAllPlacementTests.cs`.
