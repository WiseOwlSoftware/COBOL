## Entry 4327 — 2026-12-03 10:13 PST — MOVE CORRESPONDING over a subscripted group with an interior REDEFINES class

PB6721. Re-probe of `corrsub.cob` before the change: COBOL1756 warning and `NotImplementedCobolFeatureException` at run time.
Cause: `CorrOperand.ChildPlace` kept an arm, from before PlaceCursor (PB6314), that resolved a pair inside a non-alias
REDEFINES class absolutely from the root and gave up (null) when the group reference carried a subscript. The anchor
cursor reaches that storage, so the arm is deleted and every pair is the anchor cursor walked down the relative chain,
which also makes the unsubscripted case anchor-relative. Sibling arms (RenamesPlace, DebugRegisterPlace) are elementary-only
and unaffected; the remaining null path's message no longer names a REDEFINES class.

Golden `pb6721_move_corresponding_subscripted_group_interior_redefines` (85, 2002, 2014, 2023): `XY 12 ZZ` / `PQ 56 WW`.
Targeted: Unit `Corresponding` 64 passed; Conformance `pb6721` 4 passed.

