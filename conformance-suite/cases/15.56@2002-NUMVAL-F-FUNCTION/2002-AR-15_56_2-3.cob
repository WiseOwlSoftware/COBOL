      *>--- conformance-case
      *> id: 2002-AR-15_56_2-3
      *> rules: [2002-AR-15.56.2-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.56.2 AR3 (NUMVAL-F function). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. NVFCOMMA.
000300 ENVIRONMENT DIVISION.
000400 CONFIGURATION SECTION.
000500 SPECIAL-NAMES.
000600     DECIMAL-POINT IS COMMA.
000700 DATA DIVISION.
000800 WORKING-STORAGE SECTION.
000900 01 WS-A PIC 9(4).
001000 01 WS-B PIC 9(4).
       01  WS-A-E PIC ZZZ9.
       01  WS-B-E PIC ZZZ9.
001100 PROCEDURE DIVISION.
001200     COMPUTE WS-A = FUNCTION NUMVAL-F("2,5E+1")
001300     COMPUTE WS-B = FUNCTION NUMVAL-F("12,75") * 100
           MOVE WS-A TO WS-A-E
001400     DISPLAY WS-A-E
           MOVE WS-B TO WS-B-E
001500     DISPLAY WS-B-E
001600     STOP RUN.
