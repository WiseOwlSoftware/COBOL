## 2026-11-30 - item 2's file hold is withdrawn: only a shared member holds (PB6517)

Owner, 2026-11-30: "I still do not understand why sharing a file cause blocks. I've previously stated, many times now,
that the merge process should handle multiple independent changes to the same file. Only if the changes overlap will
work be needed."

Item 2 asked for every known fix in one source file to be bundled into one group, which is an efficiency rule for
planning one wave. The implementation also turned it into a HOLD against running work (`inflight.file_hold`) and a
render refusal (`dispatch_ledger.in_flight_overlaps` on any shared file). Item 1's trains added a third,
`train.select_train`'s pairwise file-disjoint rule. All three contradicted the owner's standing rule of 2026-11-02
(PB4452, PB5109). On 2026-11-30 they held 113 notes behind two branches through `Directory.Build.props` (PB6517).

The rule from now on: one wave still bundles notes that share a file (item 2's grouping stays). Running work, the
dispatch ledger and a train hold work only on a shared NOTE or a shared MEMBER (`inflight.hold`). A shared file, or a
file either side claims whole, holds nothing. Git's merge is the test of a real overlap: a train's `build` drops a
member whose merge conflicts, and the landing lane's conflict finisher resolves one at landing. PB6517's branch
deleted `file_hold`, the ledger's file refusal and the train's file-disjoint selection, and pinned the absence in the
self-tests.
