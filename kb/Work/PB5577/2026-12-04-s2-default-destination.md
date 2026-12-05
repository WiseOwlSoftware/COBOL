**2026-12-04, implementer wave 20262322 (group A): stage S2 of docs/rearchitecture/DESIGN-validate-facility.md landed (DEFAULT, DESTINATION, GR9, GR10).**

Re-probe at the base (8b8025eb9b plus the PB5580 replay): every DEFAULT and DESTINATION clause drew COBOL1708, so a 2002 program using
stage two did not compile (`dest1.cob`, EXIT 65).

What S2 builds, from §2002:13.16.16, §2002:13.16.17 and §2002:14.8.46.3:
- The data phase captures the clauses with their entry (`ClauseFacts.RecordValidationClauses`). `ValidateBinder.ScreenClauses` asks each
  entry's syntax rules once, at the start of the procedure phase, whether or not a VALIDATE statement reaches the entry:
  - DEFAULT SR1 (§2023:13.18.17.3 SR1, which also names message-tag) and DESTINATION SR3 are COBOL9097.
  - DEFAULT SR2 and DESTINATION SR1 are the MOVE statement's own screen (`MoveBinder.ScreenImplicitMove`).
  - A constant-name may stand for literal-1 (§2023:13.10.3 SR2).
  - A repeated DEFAULT or DESTINATION is COBOL2423: `ClauseCardinalities` now counts the validation-clauses sub-figure (`MetaTerms`).
    Before this change the clause list let any number through.
- Each element with a DESTINATION clause carries:
  - a default temporary of its own description;
  - the stage-one store into it: the literal or identifier by MOVE (GR2), or the implicit INITIALIZE value (GR3), or nothing for NONE;
  - the per-occurrence GR1 circumstance;
  - one MOVE per receiver, from the item and from the temporary.

  DEFAULT NONE reads GR4's own circumstance ("contains all spaces or ... elementary and ... invalid on format"). For a group this is
  wider than GR1 b: the golden's `G-NONE` group holds a numeric item.
- The emitter runs stage two whether or not checking is enabled. It holds each top-level table's occurrence count before stage one
  (GR7 c), so a DESTINATION that writes the DEPENDING item does not change the loop (the golden's `CNT`).
- GR9 and GR10 are COBOL9098, through `StorageExtent.StoreMayReach`. That method is moved from `ReportWriterBinder.SameStorageLine`,
  so the report writer's USE restriction and VALIDATE ask one answer.

Not in S2, each refused by name (COBOL7363) until its stage:
- a DEFAULT identifier that is itself an element of the operand (GR10's exception, which reads that item's own default: S4);
- a variable-length group with a DESTINATION clause;
- stages three and four reading a defaulted item.

DESTINATION SR2 names VALIDATE-STATUS, which is still COBOL1708.

Rows: the 17 rows of 13.18.17 and 13.18.18 and GR-14.9.50.4-9/-10 are re-witnessed (record_verdicts batch `w20262322a-pb5577-s2`;
SR-14.9.49.3-11 follows the moved method). The verdicts stay DOCUMENTED-NON-SUPPORT while A.4.14 is Not claimed (S5 flips them). The
2002 rows stay GAP for the reason in `closes_rows_reason`.

Goldens:
- `cases/13.18.18-DESTINATION/pb5577-validate-default-destination` (2002, 2014, 2023);
- the refusals `pb5577-default-pointer-subject`, `pb5577-destination-global-subject`, `pb5577-default-move-invalid`,
  `pb5577-default-clause-twice`, `pb5577-validate-destination-overlap`, `pb5577-validate-default-overlap` and
  `pb5577-destination-clause-below-2002` (85).

The declined goldens `declined-validate-default` and `declined-validate-destination` are deleted.
