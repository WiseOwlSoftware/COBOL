      *>--- conformance-case
      *> id: 2002-RV-15_5-T22_50
      *> rules: [2002-RV-15.5-T22.50]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.5 Table 22 row 50 (Intrinsic functions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NUMVALC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NUM PIC S9(4)V99.
       01 WS-OUT PIC -9(4).99.
       PROCEDURE DIVISION.
           COMPUTE WS-NUM = FUNCTION NUMVAL-C(" $1,234.56 ", "$")
           MOVE WS-NUM TO WS-OUT
           DISPLAY WS-OUT
           COMPUTE WS-NUM = FUNCTION NUMVAL-C("$1,234.56CR", "$")
           MOVE WS-NUM TO WS-OUT
           DISPLAY WS-OUT
           STOP RUN.
