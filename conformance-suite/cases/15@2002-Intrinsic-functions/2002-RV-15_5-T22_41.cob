      *>--- conformance-case
      *> id: 2002-RV-15_5-T22_41
      *> rules: [2002-RV-15.5-T22.41]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.5 Table 22 row 41 (Intrinsic functions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOWALG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC S9(3) VALUE 5.
       01 B PIC 9(2)V9 VALUE 1.
       01 R PIC -9(3).
       01 S PIC 9(2).9.
       PROCEDURE DIVISION.
           MOVE FUNCTION LOWEST-ALGEBRAIC(A) TO R
           DISPLAY R
           MOVE FUNCTION LOWEST-ALGEBRAIC(B) TO S
           DISPLAY S
           STOP RUN.
