## Object-reference descriptions print the name as written, not the comparison key (PB7038)

At `--std 2002` a class or interface name holding a character 2002 does not fold (U+10A0) is held as a private-use stand-in for
comparison. The SET refusal (COBOL0867) and the RAISING/GOBACK refusal (COBOL4211) printed that stand-in because
`ObjectRefDescriptor` and the run time's `ObjectReferenceOperand` carried only `Name`, which they also compare.

Re-probe on this build: `SET Q TO P` with class `CႠB` and interface `IႠB` printed `class CB ... interface IB` (stand-ins
invisible); `GOBACK RAISING R` printed the stand-in the same way.

Fix: both types gain `DisplayName` (and a `Written` accessor: display name, else the key). The descriptor's equality still
excludes it, and `ObjectReferenceSet.Refusal` compares `Name` and prints `Written`. `OoDataBinder.DescribeNamedReference` sets it from the
resolved class or interface (or the word as written when the name did not resolve or is a formal); `ObjectReferenceFacts.Facts`
fills it from the class table for descriptors built elsewhere; `RaisingBinder.RaisingObjectMismatch` prints `od.Written`. The
runtime's operand is public, so `PublicAPI.Unshipped.txt` changes (the constructor and `Deconstruct` gain the parameter, plus
`DisplayName` and `Written`).

Goldens: `pb7038-set-object-reference-names-as-written` and `pb7038-goback-raising-class-name-as-written`, each refused at 2002,
2014 and 2023 with the written names in the expected text; unit test `TheTable_PrintsTheDisplayNameAndComparesTheKey`.
Left as a lead: `RaisingTarget.Name` prints the uppercased key the same way.
