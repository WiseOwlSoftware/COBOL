## Entry 4509 — 2026-12-08 01:14 PST — The external data item identity carries no occurrence (PB6860); PB6875: the Cecil writer's portable PDB carries one MethodDebugInformation row per method

### The external data item identity carries no occurrence (PB6860)

PB6860 filed two harms for `RELATIVE KEY IS T(2)` at `--std 2002`. The re-probe showed the first is no defect: §2002:5.1.3 a) reads
a data-name-n operand as "User-defined word, including qualification and subscription if needed" and §2002:12.3.4.13.2 SR1 only adds that it may be
qualified, so the subscript is legal at 2002 (PB5602's decision, its golden still passes); the note was DISCHARGED on that half. The second half
was real: `ExternalDataItemIdentity` held an `Occurrence` string beside the `Offset` that already places the occurrence, so a subscripted key in one
program and a plain name at the same characters in another were two items and drew COBOL1575. `Occurrence` is deleted from the value, its `Key`
encoding (`<len>:<record>|<offset>|<width>`) and `DataItem.ExternalItemIdentity(occurrence)`, which still takes the subscripts to compute the offset.
Goldens (`12.3.4.13@2002-RELATIVE-KEY-CLAUSE`): `pb6860-external-relative-key-occurrence-same-item-2002` (accepted, prints `B[THIRD-REC ] KEY[   3]`) and
`pb6860-external-relative-key-occurrence-other-item-2002` (COBOL1575, a different offset). Targeted run: 31 conformance tests (pb6860, pb6771, pb5602) passed.

### PB6875: the Cecil writer's portable PDB carries one MethodDebugInformation row per method

The CIL census crashed on the cecil image of `suite/85/1985-SR-VI_6_1-p1` (`BadImageFormatException: Read out of bounds` in
`GetSequencePoints`). Re-probe on this tree reproduced it (`cil_census.py run --writers csharp,cecil`), and a dump of both PDBs showed the cause is not
a mis-encoded point: the program has no Procedure Division, so no method has a point or scope, and the Cecil PDB had 0 MethodDebugInformation rows
against 13 MethodDefs (srm: 13). Mono.Cecil writes the table only when it writes some method's debug information, and skips a method whose
`DebugInformation` was never accessed.

Fix: `CecilModuleBuilder.DefineBody` touches `method.DebugInformation` for every method with a body, so Cecil always writes the table. After it the
same compile reads 13 rows. Six of the eight differential fixtures (those without a point) had the same defect; the new
`ThePdb_HasOneMethodDebugInformationRowPerMethod_AndEveryMethodsPointsRead` theory failed on six cecil rows without the fix and passes 16 of 16 with it.
`CilWriterDifferentialTests`: 143 passed, 0 failed. No conformance golden: no ISO COBOL rule is involved, and the existing case is the witness.

