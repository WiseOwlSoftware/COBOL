      *>--- conformance-case
      *> id: 2002-GR-8_3_1_1_1_10-p1
      *> rules: [2002-GR-8.3.1.1.1.10-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.3.1.1.1.10 p1 (User-defined words). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * PROTOTYPE OF THE USER-DEFINED FUNCTION
       IDENTIFICATION DIVISION.
       FUNCTION-ID. TRIPLER IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 X PIC 9(4).
       01 R PIC 9(4).
       PROCEDURE DIVISION USING X RETURNING R.
       END FUNCTION TRIPLER.
      * PROGRAM THAT NAMES THE PROTOTYPE IN ITS REPOSITORY
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION TRIPLER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N   PIC 9(4) VALUE 14.
       01 RES PIC 9(4).
       PROCEDURE DIVISION.
           MOVE FUNCTION TRIPLER(N) TO RES
           DISPLAY RES
           STOP RUN.
       END PROGRAM MAINPROG.
      * DEFINITION OF THE USER-DEFINED FUNCTION
       IDENTIFICATION DIVISION.
       FUNCTION-ID. TRIPLER.
       DATA DIVISION.
       LINKAGE SECTION.
       01 X PIC 9(4).
       01 R PIC 9(4).
       PROCEDURE DIVISION USING X RETURNING R.
           COMPUTE R = X * 3
           GOBACK.
       END FUNCTION TRIPLER.
