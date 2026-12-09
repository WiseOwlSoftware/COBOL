**2026-12-07, decision 8's `RegisteredFormal` and `RegisteredReturning` are nodes except one producer (kb/Work PB6902 review round 1, R1-1).** PB6902 built the
registered descriptions a unit's `ProgramRegistry.Register` states as nodes: `CallEmitter.RegisteredReturning` and `CallEmitter.RegisterFormal` return the
`BoundaryItem` constructor over `NumProfileTree.Of`, the length, `ActivationDescriptionTree.Of` and a numeric formal's `CarrierLanding<T>.Instance`, and the
registrar's call takes them (`compare_oracle.py --conversion --families ProgramShell,ParametersAndLinkage`, IL and diagnostics identical; the round-1 report gives
the verdict line). The text forms `RuntimeApi.UnstatedBoundaryItem` and `RuntimeApi.CarrierLanding` were deleted with their last caller.

**What stays, and who owns it.** A non-numeric elementary formal's landing, `new MoveLanding(static __s => <record>)`, whose record is
`MovedRecordBuilder.MovedRecord` text over a run-time `MoveSending` (kb/Work PB2587). A node cannot take it (decision 7), so a unit with such a formal registers as
a run of text inside the node `Register()` (`ModuleRegistrarEmitter.EmitEntryWrapper`'s `AsText`), its other formals and its RETURNING item spliced in as holes.
This decision owns that remainder: it converts when `MovedRecordBuilder.MovedRecord` has a node form (kb/Work PB6894 lists the producer among the CALL and INVOKE
family's text), and the `AsText` run and `RegisterFormal`'s text arm are deleted then.
