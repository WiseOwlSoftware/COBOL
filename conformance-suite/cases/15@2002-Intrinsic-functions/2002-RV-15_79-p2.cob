      *>--- conformance-case
      *> id: 2002-RV-15_79-p2
      *> rules: [2002-RV-15.79-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.79 p2 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WEAK: 15.79
      *> is VARIANCE (15.72 TAN, 15.78 UPPER-CASE, 15.80 WHEN-COMPILED):
      *> 'The type of this function is numeric' governs VARIANCE, which
      *> the test never references; by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TANNUM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-C     PIC 9.99.
       PROCEDURE DIVISION.
           COMPUTE W-C ROUNDED = FUNCTION VARIANCE(1 2) + 1.25
           DISPLAY W-C
           IF FUNCTION VARIANCE(1 2) > 0.24
              AND FUNCTION VARIANCE(1 2) < 0.26
               DISPLAY "NUMERIC"
           ELSE
               DISPLAY "WRONG"
           END-IF
           STOP RUN.
