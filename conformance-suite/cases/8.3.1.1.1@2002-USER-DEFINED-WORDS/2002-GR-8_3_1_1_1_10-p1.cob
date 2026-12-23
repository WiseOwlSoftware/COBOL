      *>--- conformance-case
      *> id: 2002-GR-8_3_1_1_1_10-p1
      *> rules: [2002-GR-8.3.1.1.1.10-p1, 2014-GR-8.3.1.1.1.10-p1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:8.3.1.1.1.10 p1 (User-defined words). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> Suite rule (4): never DISPLAY an unedited numeric item. RES is
      *> PIC 9(4), and 14.9.11.4 GR 1 leaves its displayed form to the
      *> implementor; by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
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
       01 N     PIC 9(4) VALUE 14.
       01 RES   PIC 9(4) VALUE 0.
       01 RES-E PIC Z(3)9.
       PROCEDURE DIVISION.
           MOVE FUNCTION TRIPLER(N) TO RES
           MOVE RES TO RES-E
           DISPLAY RES-E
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
