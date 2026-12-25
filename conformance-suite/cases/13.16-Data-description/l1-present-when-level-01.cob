      *>--- conformance-case
      *> id: l1-present-when-level-01
      *> rules: [2002-SR-13.14.2-18, 2014-SR-13.16.2-20, SR-13.16.3-20]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: l1-present-when-level-01-ok
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> ISO §2023:13.16.3 SR20 data description entry — "The PRESENT WHEN
      *> clause shall not be specified in a data description entry that
      *> has a level number of 1 or 77."
      *>   python scripts/spec/cite.py --check 13.16.3 "The PRESENT
      *>   WHEN clause shall not be specified in a data description
      *>   entry that has a level number of 1 or 77."
      *>   -> OK  §2023:13.16.3 SR20  (Syntax rules)
      *>
      *> The fixture writes the rule's own forbidden construct, a
      *> level-1 entry carrying PRESENT WHEN (§2023:13.18.41 format 2,
      *> a clause of the VALIDATE facility), and the compiler refuses it
      *> on SR20's own ground with COBOL9097 (§2002:13.14.2 SR18 and
      *> §2014:13.16.2 SR20 say the same). Its twin for level 77 is
      *> l1-present-when-level-77. At --std 85 the clause is no
      *> syntax of the edition (COBOL0900), so the rule has no 85 leg.
      *>
      *> POSITIVE CONTROL, WHICH MUST KEEP COMPILING:
      *> conformance-suite/cases/_unassigned/declined_rw_present_varying_control.cob
      *> — report-writer PRESENT WHEN (§2023:13.18.41 format 1, Annex A.4.11
      *> item 14) is a DIFFERENT clause with the same spelling, and SR20
      *> does not govern it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1PW01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-F PIC 9.
<<     01 WS-A PIC X(4) PRESENT WHEN WS-F = 1.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
