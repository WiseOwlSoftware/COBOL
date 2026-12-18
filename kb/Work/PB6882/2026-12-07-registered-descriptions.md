**2026-12-07, decision 8's `RegisteredFormal` and `RegisteredReturning` are nodes except one producer (kb/Work PB6902 review round 1, R1-1).** PB6902 built the
registered descriptions a unit's `ProgramRegistry.Register` states as nodes: `CallEmitter.RegisteredReturning` and `CallEmitter.RegisterFormal` return the
`BoundaryItem` constructor over `NumProfileTree.Of`, the length, `ActivationDescriptionTree.Of` and a numeric formal's `CarrierLanding<T>.Instance`, and the
registrar's call takes them (`compare_oracle.py --conversion --families ProgramShell,ParametersAndLinkage`, IL and diagnostics identical; the round-1 report gives
the verdict line). The text forms `RuntimeApi.UnstatedBoundaryItem` and `RuntimeApi.CarrierLanding` were deleted with their last caller.

**The moved formal's landing is a node too.** A non-numeric elementary formal's landing (kb/Work PB2587) is `new MoveLanding(static (MoveSending __s) => <record>)`:
`CallEmitter.MoveLandingNode` builds the static lambda, and its body is `MovedRecordBuilder.MovedRecord`'s nodes over the parameter's read-only address (the struct
receiver of `MoveSending`'s members), built with the conversion's own builder (`ElementaryMoveConverter.Builder`) inside a Move family scope. So every unit registers
as the node `Register()` states; the registrar has no text run, and `RegisterFormal` returns the `BoundaryItem` node or null.
