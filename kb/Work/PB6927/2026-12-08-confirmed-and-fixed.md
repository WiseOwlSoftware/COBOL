**Confirmed by the gate, and fixed on PB6912 step 4b's branch.** The branch's whole-population gate (run
000003-20261208T192937Z) went red on one case, `ExternalRepositoryResolutionTests.AnEntryNamingAClassNoEntryPublishes_IsRepo11`:
`[ProgramShell] module R2103O.R2103O.Call: the module declares no type 'global::Cobol.R2103K.R2103K'` (8 findings). The
entry's object-reference formal names a class compiled into another assembly, as this note predicted. The other 30,519
cases passed.

The fix: `EmitModule.TextTypes` is renamed `EmitModule.OoTypes`. It now holds the object classes and interfaces that a node
names but the module does not declare: those the OO emitter writes as text, plus those the compilation imported
(`BoundCompilation.Imported`). The imported types reserve no name in the module namespace, so no emitted name moves.
After the fix: `ExternalRepositoryResolutionTests` `Passed: 33`, `EmitTreeCheckerTests` `Passed: 52`, and
`EmitTreeShapeDriftTests` `Passed: 5`.

Left for plan r2 P3: an IL printer must name an imported class by its assembly, not as a module type. `OoTypes` is deleted
when P3 declares the module's own classes and gives imported ones an assembly identity. The `EmitModule` doc comment
says this.
