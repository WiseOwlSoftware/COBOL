      *>--- conformance-case
      *> id: 2002-RV-15_46-T1_2
      *> rules: [2002-RV-15.46-T1.2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.46 Table 1 row 2 (Intrinsic functions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAXINT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-A      PIC 9(2) VALUE 3.
       01  WS-B      PIC 9(2) VALUE 17.
       01  WS-C      PIC 9(2) VALUE 5.
       01  WS-R      PIC 9(2).
       PROCEDURE DIVISION.
           COMPUTE WS-R = FUNCTION MAX(WS-A WS-B WS-C)
           DISPLAY WS-R
           COMPUTE WS-R =
               FUNCTION MOD(FUNCTION MAX(WS-A WS-B WS-C) 5)
           DISPLAY WS-R
           STOP RUN.
