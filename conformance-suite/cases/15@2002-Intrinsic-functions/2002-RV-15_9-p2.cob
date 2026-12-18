      *>--- conformance-case
      *> id: 2002-RV-15_9-p2
      *> rules: [2002-RV-15.9-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.9 p2 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NUMFUNC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 RESULT-A PIC 99.
       01 RESULT-B PIC 999.
       PROCEDURE DIVISION.
           COMPUTE RESULT-A = FUNCTION ANNUITY (0, 4) * 100
           DISPLAY RESULT-A
           COMPUTE RESULT-B = (FUNCTION ANNUITY (0, 4) + 1) * 100
           DISPLAY RESULT-B
           IF FUNCTION ANNUITY (0, 2) = 0.5
              DISPLAY "NUMERIC"
           ELSE
              DISPLAY "WRONG"
           END-IF
           STOP RUN.
