      *>--- conformance-case
      *> id: 2002-AR-15_33_2-1
      *> rules: [2002-AR-15.33.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.33.2 AR1 (HIGHEST-ALGEBRAIC function). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. HIALG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC S9(3)V99 VALUE 1.
       01 E PIC -ZZ9.9.
       01 R PIC 9(4).99.
       PROCEDURE DIVISION.
           MOVE FUNCTION HIGHEST-ALGEBRAIC(A) TO R
           DISPLAY R
           MOVE FUNCTION HIGHEST-ALGEBRAIC(E) TO R
           DISPLAY R
           COMPUTE R = FUNCTION HIGHEST-ALGEBRAIC(A) + 0.01
           DISPLAY R
           STOP RUN.
