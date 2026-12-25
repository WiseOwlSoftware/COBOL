      *>--- conformance-case
      *> id: l1-present-when-level-01-ok
      *> rules: [2002-SR-13.14.2-18, 2014-SR-13.16.2-20, SR-13.16.3-20]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> The control of l1-present-when-level-01: the same entry, with
      *> the same PRESENT WHEN clause, at level 05 under a group, where
      *> SR20 permits it. The clause is in both programs and both mark
      *> it, so a report of the clause alone (it is obsolete from 2023,
      *> F.2) does not pass the test.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1PW01-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-F PIC 9.
       01 WS-R.
<<        05 WS-A PIC X(4) PRESENT WHEN WS-F = 1.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
