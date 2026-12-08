**2026-12-07, a correction from kb/Work PB6902 review round 1 (R1-1): this note never owned the registered formal and RETURNING descriptions.** PB6902's step 5a left every
`ProgramRegistry.Register` line with a formal or a RETURNING item on text and named this note as its owner. That was wrong twice: the profile and description parts
were already nodes (`NumProfileTree.Of`, `ActivationDescriptionTree.Of`), and this note's shapes are the group MOVE and MOVE CORRESPONDING stores, not the
registration. The registered descriptions are kb/Work PB6882 decision 8's (`RegisteredFormal`, `RegisteredReturning`), and PB6902 round 1 built them as nodes
(`CallEmitter.RegisterFormal`, `RegisteredReturning`, the `BoundaryItem` constructor). The one fact that stays text is a non-numeric elementary formal's `MoveLanding`,
whose record is `MovedRecordBuilder.MovedRecord` text. That producer is already this note's line "`MovedRecordBuilder`, the record an activation boundary fills";
its registration consumer is recorded under PB6882 (`kb/Work/PB6882/2026-12-07-registered-descriptions.md`). Nothing in this note's closing condition changes.
