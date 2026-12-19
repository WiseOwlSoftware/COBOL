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
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG: Rule
      *> 15.64 p2 (REM): "The type of this function is numeric." The
      *> test DISPLAYs the unedited numeric item X, which the
      *> portability rules forbid; it also mostly exercises SQRT, SIN,
      *> SIGN; by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NUMFUN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E PIC -9.9.
       PROCEDURE DIVISION.
           COMPUTE E ROUNDED = FUNCTION REM(11.5, 4)
           DISPLAY E
           COMPUTE E ROUNDED = FUNCTION REM(-11.5, 4)
           DISPLAY E
           IF FUNCTION REM(11.5, 4) > 3
               DISPLAY "NUMERIC"
           ELSE
               DISPLAY "OTHER"
           END-IF
           STOP RUN.
