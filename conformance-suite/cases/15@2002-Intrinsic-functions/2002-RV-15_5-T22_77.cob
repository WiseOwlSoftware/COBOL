      *>--- conformance-case
      *> id: 2002-RV-15_5-T22_77
      *> rules: [2002-RV-15.5-T22.77, 1989-RV-A.2.38.1-p1,
      *>    1989-RV-A.2.44.1-p1]
      *> accept: [85, 2002]
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *>---
      *> §2002:15.5 Table 22 row 77 (Intrinsic functions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALPHFN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC A(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF FUNCTION UPPER-CASE(WS-A) IS NUMERIC
               DISPLAY "NUMERIC"
           ELSE
               DISPLAY "NOT NUMERIC"
           END-IF
           IF FUNCTION REVERSE(WS-A) IS NUMERIC
               DISPLAY "NUMERIC"
           ELSE
               DISPLAY "NOT NUMERIC"
           END-IF
           STOP RUN.
