**Finding (finisher of wave 20262399 group A): the same root reached an imported class, and it was a red, not a latent one.**
A record field `USAGE OBJECT REFERENCE P5580A`, where P5580A is a CARRIED class imported from another group, is typed by its
library's class interface, `global::Cobol.P5580LIB.__CLASSIF_P5580A`, as a `ModuleType`. `ProgramEmitter.Emit` admitted a
carried class's interfaces in `EmitModule.OoTypes` for the group's own classes only, so the tree's check refused the module
(`ExternalRepositoryClassImportTests.AClassOfSeveralSuperclasses_IsImportedWithItsWholeLineage`, the gate at `17e0d8d68c`).

**Interim fix (landed with PB6939's branch).** One census, `OoClassSymbol.ReferenceClrNames` (the two halves, and both
interfaces when the class is carried), read for the group's classes and the imported ones alike;
`OoClassReferenceClrNamesTests` holds every typed reference shape against it.

**Why the fix above is still the fix, and why it did not fit.** `RuntimeType` is resolved by the IL printer only from the
runtime catalogue (`IlReferences.Runtime`: a type in no catalogue entry is an `IlModelException`), so a type of an imported
assembly needs a tree type of its own (an assembly the module references, by `ImportedFrom.AssemblyName` and
`ClrNamespace`), resolved by both printers. The binder's `ClassRef` carries the type name alone, and `Carrier.KeyText` is a
wire contract (separately compiled programs compare it), so the origin has to ride beside it, not in it. BASE is the runtime's unless the group declares
its own, so its type is decided per group. No OO family is converted, so no IL printer reads these types yet; the change
belongs with the first OO family's conversion.
