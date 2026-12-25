      *>--- conformance-case
      *> id: l1-present-when-level-77
      *> rules: [2002-SR-13.14.2-18, 2014-SR-13.16.2-20, SR-13.16.3-20]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: l1-present-when-level-77-ok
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
      *> level-77 entry carrying PRESENT WHEN (§2023:13.18.41 format 2,
      *> a clause of the VALIDATE facility), and the compiler refuses it
      *> on SR20's own ground with COBOL9097 (§2002:13.14.2 SR18 and
      *> §2014:13.16.2 SR20 say the same). SR20 names two level numbers,
      *> so each has its own fixture; the level-1 twin is
      *> l1-present-when-level-01. At --std 85 the clause is no syntax of
      *> the edition (COBOL0900), so the rule has no 85 leg.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1PW77.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-F PIC 9.
<<     77 WS-A PIC X(4) PRESENT WHEN WS-F = 1.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
