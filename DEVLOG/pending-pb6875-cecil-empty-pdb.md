## PB6875: the Cecil writer's portable PDB carries one MethodDebugInformation row per method

The CIL census crashed on the cecil image of `suite/85/1985-SR-VI_6_1-p1` (`BadImageFormatException: Read out of bounds` in
`GetSequencePoints`). Re-probe on this tree reproduced it (`cil_census.py run --writers csharp,cecil`), and a dump of both PDBs showed the cause is not
a mis-encoded point: the program has no Procedure Division, so no method has a point or scope, and the Cecil PDB had 0 MethodDebugInformation rows
against 13 MethodDefs (srm: 13). Mono.Cecil writes the table only when it writes some method's debug information, and skips a method whose
`DebugInformation` was never accessed.

Fix: `CecilModuleBuilder.DefineBody` touches `method.DebugInformation` for every method with a body, so Cecil always writes the table. After it the
same compile reads 13 rows. Six of the eight differential fixtures (those without a point) had the same defect; the new
`ThePdb_HasOneMethodDebugInformationRowPerMethod_AndEveryMethodsPointsRead` theory failed on six cecil rows without the fix and passes 16 of 16 with it.
`CilWriterDifferentialTests`: 143 passed, 0 failed. No conformance golden: no ISO COBOL rule is involved, and the existing case is the witness.
