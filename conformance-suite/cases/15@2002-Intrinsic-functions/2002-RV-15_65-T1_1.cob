      *>--- conformance-case
      *> id: 2002-RV-15_65-T1_1
      *> rules: [2002-RV-15.65-T1.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.65 Table 1 row 1 (Intrinsic functions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAXALPHA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-A      PIC A(5) VALUE "APPLE".
       01  WS-B      PIC A(3) VALUE "FIG".
       01  WS-OUT    PIC X(10).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "[" FUNCTION MAX (WS-A WS-B) "]"
           MOVE FUNCTION MAX (WS-A WS-B) TO WS-OUT
           DISPLAY "[" WS-OUT "]"
           DISPLAY "[" FUNCTION MAX (WS-A WS-B) (1:2) "]"
           STOP RUN.
