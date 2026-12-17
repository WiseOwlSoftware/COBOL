      *>--- conformance-case
      *> id: 2002-RV-15_5-T22_1
      *> rules: [2002-RV-15.5-T22.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.5 Table 22 row 1 (Intrinsic functions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ABSTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-NEG PIC S9V9 VALUE -2.5.
       PROCEDURE DIVISION.
           IF FUNCTION ABS(-7) = 7
               DISPLAY "INT OK"
           ELSE
               DISPLAY "INT BAD"
           END-IF
           IF FUNCTION ABS(W-NEG) = 2.5
               DISPLAY "NUM OK"
           ELSE
               DISPLAY "NUM BAD"
           END-IF
           IF FUNCTION ABS(3) = 3
               DISPLAY "POS OK"
           ELSE
               DISPLAY "POS BAD"
           END-IF
           STOP RUN.
