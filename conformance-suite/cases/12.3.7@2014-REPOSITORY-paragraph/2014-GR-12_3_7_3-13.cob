      *>--- conformance-case
      *> id: 2014-GR-12_3_7_3-13
      *> rules: [2014-GR-12.3.7.3-13]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:12.3.7.3 GR13 (REPOSITORY paragraph). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r9 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PMAIN8.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION REVERSE INTRINSIC.
       PROCEDURE DIVISION.
           CALL "INNER4"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNER4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
           DISPLAY REVERSE(W)
           GOBACK.
       END PROGRAM INNER4.
       END PROGRAM PMAIN8.
