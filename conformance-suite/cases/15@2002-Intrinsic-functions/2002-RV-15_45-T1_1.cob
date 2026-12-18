      *>--- conformance-case
      *> id: 2002-RV-15_45-T1_1
      *> rules: [2002-RV-15.45-T1.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.45 Table 1 row 1 (Intrinsic functions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WA PIC A(5) VALUE "ABCDE".
       01 WX PIC X(2).
       PROCEDURE DIVISION.
           MOVE FUNCTION REVERSE(WA)(1:2) TO WX
           DISPLAY WX
           STOP RUN.
