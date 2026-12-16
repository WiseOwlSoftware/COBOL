## Entry 4809 — 2026-12-15 18:40 PST — PB5577: VALIDATE builds the VARYING clause, the edited-picture check, GR7c, GR8 and VALIDATE-STATUS

- **VARYING (§2023:13.18.64, §2002:13.16.62).** The validation leg was declined (COBOL1708). Counters are now established for each
  occurrence at each stage, readable in DESTINATION subscripts, DEFAULT identifiers and conditions; a noninteger FROM or BY raises the
  fatal EC-VALIDATE-VARYING and ends the statement. A table identifier-1 is one occurrence of gives its counters that occurrence's
  values (an implementor choice where the standard is silent). SR1 to SR3 are COBOL9097. `BoundReportVaryingRef` became
  `BoundVaryingCounterRef`, and report writer and VALIDATE share `VaryingCounterModel` and `VaryingCounters.Integer`.
- **The edited-picture format check (§2023:13.18.40.4 GR15, GR19).** Stage one refused an operand holding an edited item (COBOL7363).
  It now tests each edited item: a numeric-edited content must be a possible editing result, by the same round trip the de-editing
  MOVE makes (the three de-editors share one core with the new `ConformsToPicture` predicates, so the MOVE and VALIDATE cannot
  disagree). Alphanumeric-edited and national-edited items are checked position by position. A format-2 picture is checked under the
  locale in effect.
- **PRESENT WHEN at level 1 or 77 (§2023:13.16.3 SR20).** Lifting the clause's decline had left this rule unchecked, so the entry
  compiled. It is now COBOL9097, and 2002-SR-13.14.2-18 goes from DIVERGES to CONFORMS.
- **GR7c and GR8 (§2023:14.9.50.4).** Stage one now reads an OCCURS DEPENDING count where its walk meets the table, and every later stage
  uses that count. Before, the count was read ahead of stage one and only when stage two ran. A record of a RECORD VARYING ... DEPENDING file
  is now validated as though filled with spaces beyond its length, and its own image is put back before stage five. Before, it was
  validated as stored, with no diagnostic.
- **VALIDATE-STATUS (§2023:13.18.62, stage five of §2023:14.9.50.4 GR6e).** The clause was refused by name (COBOL1708). After the
  exception conditions, each entry whose FOR phrase names an element of the operand now tries its clauses in the order written: ERROR
  or NO ERROR, with or without ON, moves literal-1 or identifier-1 to the subject; when none takes effect the subject is initialized;
  an entry with OCCURS takes one status per occurrence. SR1 to SR8, VALIDATE SR3 (COBOL4779) and DESTINATION SR2 are screened, SR4 once
  the whole group is bound. Tested by the Annex E.19.7.1 example and 15 refusal goldens.
- **The decline is gone.** `DeclinedFacilityPass`, COBOL1708 and the `PermissiveInert` descriptor flag are deleted; the grammar
  fragment is `CobolValidation.g4`. Annex A.4.14 is claimed Partial: the shapes still refused by name (COBOL7363) are kb/Work PB7235.
  The 86 rows the `validate-only` selector held are re-recorded (82 CONFORMS, 4 PARTIAL), and Annex A.1 item 86 has its §7 row.
- **§2023:13.18.63.3 SR25's format-5 leg.** A content-validation entry under a CONSTANT RECORD entry compiled; it is now COBOL2406.
