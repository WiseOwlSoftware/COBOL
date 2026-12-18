      *>--- conformance-case
      *> id: 2002-RV-15_33-T1_1
      *> rules: [2002-RV-15.33-T1.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.33 Table 1 row 1 (Intrinsic functions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FNTYPE2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-A        PIC X(3).
       01  WS-N        PIC 99.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION UPPER-CASE("abc") TO WS-A
           DISPLAY WS-A
           COMPUTE WS-N = FUNCTION NUMVAL("12") + 1
           DISPLAY WS-N
           STOP RUN.
