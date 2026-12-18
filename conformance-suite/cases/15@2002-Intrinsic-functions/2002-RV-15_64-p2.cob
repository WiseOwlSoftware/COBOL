      *>--- conformance-case
      *> id: 2002-RV-15_64-p2
      *> rules: [2002-RV-15.64-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.64 p2 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NUMFUN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 99.
       PROCEDURE DIVISION.
           COMPUTE X ROUNDED = FUNCTION REM(11, 4) + 1
           DISPLAY X
           COMPUTE X ROUNDED = FUNCTION SQRT(16) + 1
           DISPLAY X
           COMPUTE X ROUNDED = FUNCTION SIN(0) + 1
           DISPLAY X
           COMPUTE X ROUNDED = FUNCTION SIGN(-3) + 2
           DISPLAY X
           IF FUNCTION REM(11, 4) = 3
               DISPLAY "NUMERIC"
           ELSE
               DISPLAY "OTHER"
           END-IF
           STOP RUN.
