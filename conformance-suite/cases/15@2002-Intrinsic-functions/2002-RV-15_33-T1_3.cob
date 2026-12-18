      *>--- conformance-case
      *> id: 2002-RV-15_33-T1_3
      *> rules: [2002-RV-15.33-T1.3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.33 Table 1 row 3 (Intrinsic functions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATNUM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-NAT     PIC N(4) VALUE N"  12".
       01  WS-SUM     PIC 99.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE WS-SUM = FUNCTION NUMVAL (WS-NAT) + 1
           DISPLAY WS-SUM
           STOP RUN.
