# PB6894: GR9's variable-length group MOVE and the occurs-depending group receiver are Move nodes (landing, 2026-12-15)

This file stands beside the note (CLAUDE.md rule 8). It lands the note's last unblocked shapes and closes it, handing each remaining line to the note that owns it.

- **Re-probe** (main b89010fd61): `MOVE D1 TO D2` (two variable-length groups of one shape), `MOVE D1 TO D3` (reshaped), `MOVE FG TO DT1` and `MOVE DT1 TO FG`
  (a fixed-length group opposite a dynamic-capacity table, §2023:8.5.1.12.3), `MOVE DO1 TO DO2` (an OCCURS DEPENDING table whose data-name-1 lies outside), and
  `MOVE "ABCDEFGHIJ" TO V1` / `TO V3` (an occurs-depending group receiver, data-name-1 inside and outside) were text, e.g. `D2.FromVarImage(D1.AsVarImage(true));`
  and `V3.FromImage(CobolString.WindowInto(V3.AsImage(), 1, CobolTable.OdoExtentChars(…), CobolString.Store("ABCDEFGHIJ", 10)));`. Each probe printed the same
  run output and the same Roslyn IL before and after.
- **Built**: `GroupMove.TryVariableLength` and `VarGroupCarrier`, `MoveEmitter.VariableLengthGroupMove` as nodes (§2023:14.9.25.4 GR9); `PlaceTree.VarGroupImage` and
  `WriteVarGroupImage`, the record-struct arms of `PlaceRenderer.VarGroupImage` and `WriteVarGroupImage` (the composition decided once, `PlaceRenderer.VarGroupOperandStruct`);
  `RecordStructMembers.AsVarImage` and `FromVarImage`, whose names `GroupImageCodec` now declares from the same constants; `PlaceTree.WriteGroupImage`'s occurs-depending
  arms (§2023:13.18.38.4 GR8a's splice and GR8b's whole image). The last also converts SET of an occurs-depending group's condition-name (kb/Work PB6874's family), whose
  test now expects the node.
- **PlaceTree change** (named for kb/Work PB6878's owner): `WriteGroupImage` builds `OdoGroupPlace` instead of refusing it; `VarGroupImage` and `WriteVarGroupImage` are new
  and refuse a storage cell's window.
- **Handed on** (the note's remaining lines, none a MOVE-family prerequisite any longer): a group in a storage cell, every window, view, alias and register place, and a
  REDEFINES view's window-offset anchor: kb/Work PB6878. A numeric function value and every computed sender, and ADD and SUBTRACT CORRESPONDING pairs: the arithmetic
  families' conversion (the plan's package 2-5). `MovedRecordBuilder`'s activation-boundary record: the CALL and INVOKE family. A floating-point sender's IEEE image landed
  with kb/Work PB6886. `MoveEmitter.EmitGroupMove`'s and `EmitGroupToElementaryMove`'s text arms stay for those shapes, so the closing condition's deletion moves with them.
- **Proof**: `dotnet test tests/WiseOwl.Cobol.Tests.Unit`: 44645 passed, 0 failed. `dotnet test tests/WiseOwl.Cobol.Tests.Conformance`: 32057 passed, 0 failed. New unit tests
  `GroupMoveTests.AVariableLengthGroupMove_IsAMoveStatementNode` and `AnOccursDependingReceiver_IsAMoveStatementNode`; `SetNodesTests.ASetOfConditionNames_IsTheValueRecipeStoredAsNodes`
  now expects the occurs-depending SET as a node (9).
