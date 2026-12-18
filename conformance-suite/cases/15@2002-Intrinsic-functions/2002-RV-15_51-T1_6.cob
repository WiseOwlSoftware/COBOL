      *>--- conformance-case
      *> id: 2002-RV-15_51-T1_6
      *> rules: [2002-RV-15.51-T1.6]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.51 Table 1 row 6 (Intrinsic functions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. MIXARGS.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 WS-INT     PIC 9       VALUE 3.
000600 01 WS-NUM     PIC 9V99    VALUE 2.5.
000700 01 WS-E1      PIC 9.99.
000800 01 WS-E2      PIC 9.99.
000900 PROCEDURE DIVISION.
001000     MOVE FUNCTION MIN (WS-INT, WS-NUM) TO WS-E1
001100     DISPLAY WS-E1
001200     MOVE FUNCTION MAX (1, 1.75) TO WS-E2
001300     DISPLAY WS-E2
001400     STOP RUN.
