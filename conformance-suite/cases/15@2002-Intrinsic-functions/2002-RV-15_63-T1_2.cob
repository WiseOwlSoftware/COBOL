      *>--- conformance-case
      *> id: 2002-RV-15_63-T1_2
      *> rules: [2002-RV-15.63-T1.2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.63 Table 1 row 2 (Intrinsic functions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. MIXARG.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 WS-I PIC 9 VALUE 3.
000600 01 WS-N PIC 9V9 VALUE 2.5.
000700 01 WS-OUT PIC 9.9.
000800 PROCEDURE DIVISION.
000900     MOVE FUNCTION MAX (WS-I WS-N) TO WS-OUT
001000     DISPLAY WS-OUT
001100     MOVE FUNCTION MIN (WS-I WS-N) TO WS-OUT
001200     DISPLAY WS-OUT
001300     COMPUTE WS-OUT = FUNCTION MAX (1 0.5) + 0.2
001400     DISPLAY WS-OUT
001500     STOP RUN.
