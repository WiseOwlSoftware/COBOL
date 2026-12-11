## PB6242 decision (2026-12-10): the rewriter is the one decider; scheduled with the front-end fact, owner R2 parser-tree wave

Re-read on this tree: the two deciders still exist (`DebuggingLineRewriter.DeclaresMode` with its `UnitFrame` inheritance, and
`DataBinder`'s `debuggingModeClause` with `ConfigurationStep.Inherit`). The decision the note's target states stands: the rewriter,
which must decide before the parse, records the set of unit headers whose mode is on beside `TokenRetypes`, and the binder and
`ProcedureTableBuilder.DeclCollectSection` read that fact. It is not done in this branch because it adds a new field to the front
end's result and moves the binder's input for the 1985 USE FOR DEBUGGING section rule (§1985:XV.2.1.3 GR2), which the whole 1985
debugging population exercises, so it needs the §4 oracle and a full gate of its own, and it should land together with
PB6244's `FrontendResult` record (the same type carries the new fact). Until then the drift between the two is pinned by the
existing PB1088 witness. Tag: 1985 stays, because the rule it unifies is a 1985 rule.
