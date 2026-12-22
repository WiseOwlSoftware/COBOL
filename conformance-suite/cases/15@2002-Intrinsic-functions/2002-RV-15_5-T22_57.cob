      *>--- conformance-case
      *> id: 2002-RV-15_5-T22_57
      *> rules: [2002-RV-15.5-T22.57, 2014-RV-15.6-T22.64]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.5 Table 22 row 57 (Intrinsic functions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2002 w3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RNDT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9V9(8).
       01 B PIC 9V9(8).
       01 C PIC 9V9(8).
       01 D PIC 9V9(8).
       01 BAD PIC 9 VALUE 0.
       PROCEDURE DIVISION.
           COMPUTE A = FUNCTION RANDOM(5)
           COMPUTE B = FUNCTION RANDOM
           COMPUTE C = FUNCTION RANDOM(5)
           COMPUTE D = FUNCTION RANDOM
           IF FUNCTION RANDOM(7) < 0 OR FUNCTION RANDOM >= 1
              MOVE 1 TO BAD
           END-IF
           IF A = C DISPLAY "RESTART SAME" ELSE DISPLAY "RESTART DIFF".
           IF B = D DISPLAY "NEXT SAME" ELSE DISPLAY "NEXT DIFF".
           IF A = B DISPLAY "A=B" ELSE DISPLAY "A NOT B".
           DISPLAY "RANGE " BAD
           STOP RUN.
