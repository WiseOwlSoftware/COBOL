# PB5577 stage S4, in part: the relation check of an element whose content check activates a function (2026-12-14, account 1, w20262488a)

Built: item 2 of `2026-12-11-s4-invalid-clause.md`'s list. An element with an INVALID clause and a content-validation entry whose WHEN
phrase activates a function was refused (COBOL7363 in `ValidateBinder.TryRelationOf`): stage four asked the content check again to learn
whether the indicator was still valid (§2023:13.18.31.4 GR2: "The INVALID clause takes effect only if the item's associated internal
indicator is still set to its initial valid value"), which would activate the function a second time (§2023:8.4.3.2.4 GR1).

- Stage four now reads stage three's answer instead of asking it again. An element outside every loop reads its own indicator
  (`ind == Valid`). For an element of a table with a content check and an INVALID clause, stage three appends each occurrence's answer
  to a per-statement list in walk order and stage four reads it back by a cursor (§2023:14.9.50.4 GR5: "internal indicators are assigned
  independently to each occurrence of the data item"). Both stages walk the same loops over the same counts, and neither changes the
  operand.
- Stage three runs whenever stage four reads its answer, EC-VALIDATE-CONTENT enabled or not, so it runs in full before stage four
  (§2023:14.9.50.4 GR4: "Each stage is executed for all the elements of the operand before each next stage"). Before this change, with
  content checking off, stage four asked the content check inline, element by element.
- Golden: `cases/14.9.50-VALIDATE/pb5577-validate-relation-after-content-function` (2002, 2014, 2023). Its refusal below 2002 is the
  INVALID clause's own, `cases/13.18.31-INVALID/pb5577-invalid-clause-below-2002` (COBOL0900 at 85).
- Rows: none re-verdicted. The module stays Not claimed until S5.

The rest of S4, in order: PRESENT WHEN format 2 and the REDEFINES selection; the VARYING counters; the held inner ODO count and the
per-occurrence indicators (GR7 c); RECORD VARYING padding (GR8); the edited-picture format check.
