# PB6979: what the Call method's conversion needs, measured (2026-12-14, wave 20262488 group C)

The group landed PB6977 first: the APPLY COMMIT and CD members, and an instance `MethodGroup`. Then it measured `EmitCallMethod` at
its head, and did not start the conversion. The method still writes these runs of text through the program class's `CodeWriter`:

- the per-activation data-pointer seeds (`OoEmitter.ActivationPointerSeeds`, text pairs);
- the LOCAL-STORAGE re-initialization (`RootDecl`/`MethodRedefinesBackingDecl`, whose initializers are holes already) and the index cells;
- every formal's adoption (`FormalAdopt`: nine `CobolArgAdapt` forms, two generic, and the `static () =>` unbound factory);
- the area formal's local carrier and guards;
- the copy-in (`PlaceRenderer.WriteVarGroupImage`, `CallEmitter.BoundaryCopyWrite`, `PlaceRenderer.Write`) and the copy-out
  (`PlaceRenderer.VarGroupBoundaryImage`, `CallEmitter.CallStringRead`, `PlaceRenderer.Read`);
- the ANY LENGTH RETURNING seed and the RETURNING delivery (`ReturningDelivery`: `CallEmitter.AreaOf`, `BoundaryAtoms`, `ObjectReferenceAs`);
- the `try`/filtered `catch`/`finally` of the copy-out arm. `OoEmitter.EmitMethod` already builds this one as nodes (PB7003), and the conversion can share it.

The structural statements have every node they need: the `CobolArgAdapt` members are in `RuntimeRefs`, `GroupAtomTable.RefNode`,
`DataEmitter.AreaFormalShape(EmitBuilder, …)`, `Lambda`, `Try` with a filtered `Catch`. The place-dependent ones do not. A formal is
a 01 or 77 item of the linkage section, and it may be a REDEFINES view's window, a variable-length group in a cell, or a group with no
image. `PlaceTree` builds none of these (`PlaceTree.UnbuiltPlaceException`), so each read and each store needs a text fallback.
No member may write that fallback and leave the ratchet.

**What the conversion needs first: the call boundary's primitives, on the record-area pattern (PB6999, PB6977).** One class, the
twin of `RecordAreaStore`, should hold `TryStringRead`, `TryStringWrite`, `TryBoundaryCopyWrite`, `TryVarGroupImage` and
`TryWriteVarGroupImage` as nodes, arm for arm with `CallEmitter.CallStringRead`, `CallStringWrite`, `BoundaryCopyWrite` and
`PlaceRenderer.VarGroupBoundaryImage`/`WriteVarGroupImage`. Its text fallback should go through two door members: an expression
door, the shape of `RecordAreaImage.Expr`, and a statement door, the shape of `SequentialIoEmitter.EmitImageInto`.
`EmitCallMethod`, `OoEmitter.EmitMethod`'s copy-in and copy-out, and PB6978's report members all need the same primitives. Two door
members join the ratchet, and the members that convert onto them leave it. Then `EmitCallMethod` converts with
`compare_oracle.py --conversion --families ParametersAndLinkage,ProgramShell`. One group with nothing else should do it: the
conversion touches about 180 lines and every `CallCrossing` arm, and each arm needs the identical-IL proof.
