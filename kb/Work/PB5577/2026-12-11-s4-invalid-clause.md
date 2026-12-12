# PB5577 stage S4, in part: the INVALID clause and the relation stage (2026-12-11, account 1, w20262466b)

Built: VALIDATE stage four, relation validation (§2002:14.8.46.3 GR6d; §2023:14.9.50.4 GR6), and stage five's EC-VALIDATE-RELATION.

- The INVALID clause (§2002:13.16.29; §2023:13.18.31) binds from COBOL-2002. Every clause an entry writes is kept
  (`ValidationClauses.Invalid`), and stage four joins their conditions by OR (GR6d). SR1 (a subject of class index, message-tag,
  object or pointer) is COBOL9097, asked through `ValidateBinder.SubjectClassAdmits`, the one screen DEFAULT SR1 now shares.
- Stage four checks a subordinate before its group. It checks an element only while its indicator is still valid
  (§2023:13.18.31.4 GR2), so it asks the format and content tests again, as stage three asks the format test. A true condition sets
  bit 4.
- Grammar: after the VALUE clause of an entry that is not level 88, `INVALID WHEN` was read as the VALUE clause's format-5 phrase and
  refused by SR33 (COBOL2167). That rejected legal source. `CobolParserCoreBase.contentValidationPhraseHere` now reads it as the
  INVALID clause, its one conforming reading. `IS INVALID` there stays SR33's.
- Goldens:
  - `cases/14.9.50-VALIDATE/pb5577-validate-relation-stage` (2002, 2014, 2023)
  - `cases/13.18.31-INVALID/pb5577-invalid-clause-below-2002` (COBOL0900 at 85)
  - `cases/13.18.31-INVALID/pb5577-invalid-pointer-subject` (COBOL9097)
  - `cases/14.9.50-VALIDATE/pb5577-validate-relation-reads-operand` (COBOL7363)
  - `cases/13.18.63-VALUE/pb5577-value-is-invalid-at-non-88` (COBOL2167)
- Rows re-pointed (verdicts unchanged; the module stays Not claimed until S5): FMT-13.18.31.2, SR-13.18.31.3-1, GR-13.18.31.4-1,
  GR-13.18.31.4-2, GR-13.18.31.4-3, GR-14.9.50.4-5 and GR-14.9.50.4-6.

The rest of S4, in order:
1. The default-value substitution of §2023:13.18.17.4 GR1 in the WHEN and INVALID WHEN conditions. Today a condition that reads
   storage of the operand is COBOL7363, in `ValidateBinder.BindWhen`. The bound condition needs the place of each element it reads
   replaced by "the default when one is established, else the item", per occurrence. No bound-tree rewriter exists, so this is its own
   mechanism.
2. A relation check for an element whose content check activates a function. Today this is COBOL7363, in `TryRelationOf`. It needs
   the content result per occurrence, not the test asked again.
3. PRESENT WHEN format 2 and the selection among REDEFINES views (§2002:13.16.42.3 GR3), with the NotProcessed indicator.
4. The VARYING counters.
5. The held inner ODO count and per-occurrence indicators (GR7 c).
6. RECORD VARYING padding (GR8).
7. The edited-picture format check.
