# PB5577 stage S4, in part: the default value a VALIDATE condition reads (2026-12-12, account 1, w20262475a)

Built: §2023:13.18.17.4 GR1 (§2002:13.16.16.3 GR1) inside the conditions VALIDATE evaluates after stage one: "any subsequent reference
to that data item during the execution of the current VALIDATE statement uses the default value rather than the actual content of the
item". Item 1 of `2026-12-11-s4-invalid-clause.md`'s list.

- `ValidateBinder.BindWhen` hands each WHEN phrase (stage three) and INVALID clause (stage four) condition to
  `ValidateDefaultReads.Substitute`, which asks `ValidateBinder.ReadOf` of every reference. A reference to an element of the operand whose
  default can differ from its content (a DEFAULT clause's value; the INITIALIZE value of an item with a format test; a national group's)
  reads the default where GR1's circumstance holds for the occurrence it names, and the content otherwise. Each simple condition `c` that
  makes reference `r` becomes `(established(r) AND c[r := default]) OR (NOT established(r) AND c)`.
- Reached: a relation's, class or sign condition's operand, an arithmetic or boolean term, an intrinsic function's argument, a
  condition-name's conditional variable, a reference modification of the item (rebuilt over the default by `RefModBinder.RefModView`).
- The statement's default values are one `ValidateDefault` per element (`BoundValidate.Defaults`), filled once ahead of stage one and
  shared with stages two and three (`ValidateBinder.TryHoldDefault`). `ValidateElement.DefaultFromClause`/`DefaultInitialize` are gone:
  the per-occurrence fill at stage one was the same value.
- Fixed with it (a silent wrong answer, re-probed on the base): a condition-name over a defaulted item escaped the old COBOL7363 screen,
  because the reference walk leaves a condition-name's conditional variable out as an implicit operand, so `INVALID WHEN N-SEVEN` over
  `N PIC 9 DEFAULT 7` holding "A" read the content and raised no EC-VALIDATE-RELATION. It now reads 7.
- Fixed with it: `UsageCollectionPass.Visit(BoundValidate)` never visited `ValidateElement.RelationInvalid`.

Still refused (COBOL7363): such a reference in a subscript, a reference modifier's position or the argument of a function activated
ahead of the test; a reference when identifier-1 is a table element (a reference may name an occurrence outside the operand); a reference
through another view of the item.

Goldens: `cases/13.18.17-DEFAULT/pb5577-validate-condition-reads-default` (2002, 2014, 2023), the refusals
`pb5577-validate-condition-reads-other-occurrence` (COBOL7363) and `pb5577-validate-condition-reads-default-below-2002` (COBOL0900 at 85).
`pb5577-validate-relation-reads-operand` is deleted: the program it refused is built.

Rows re-witnessed (verdicts unchanged while A.4.14 is Not claimed): GR-13.18.17.4-1, GR-13.18.17.4-3, GR-13.18.31.4-3,
GR-13.18.63.4-27 (batch `w20262475a-pb5577-s4-default-reads`).

The rest of S4, in order: the relation check of an element whose content check activates a function; PRESENT WHEN format 2 and the
REDEFINES selection; the VARYING counters; the held inner ODO count and per-occurrence indicators (GR7 c); RECORD VARYING padding (GR8);
the edited-picture format check.
