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
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TANNUM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-C     PIC 9.99.
       PROCEDURE DIVISION.
           COMPUTE W-C = FUNCTION TAN(0) + 1.25
           DISPLAY W-C
           IF FUNCTION TAN(0) = 0
               DISPLAY "NUMERIC"
           ELSE
               DISPLAY "WRONG"
           END-IF
           STOP RUN.
