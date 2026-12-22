      *>--- conformance-case
      *> id: 2014-GR-12_3_7_3-12
      *> rules: [2014-GR-12.3.7.3-12]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:12.3.7.3 GR12 (REPOSITORY paragraph). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r9 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. REVERSE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC X(3).
       01 R PIC X(3).
       PROCEDURE DIVISION USING A RETURNING R.
           MOVE "XYZ" TO R.
       END FUNCTION REVERSE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PMAIN7.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION REVERSE.
       PROCEDURE DIVISION.
           CALL "INNER3" CALL "SIBLING"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNER3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
           DISPLAY FUNCTION REVERSE(W)
           GOBACK.
       END PROGRAM INNER3.
       END PROGRAM PMAIN7.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SIBLING.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
           DISPLAY FUNCTION REVERSE(W)
           GOBACK.
       END PROGRAM SIBLING.
