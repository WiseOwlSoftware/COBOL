      *>--- conformance-case
      *> id: 2002-RV-15_5-T22_24
      *> rules: [2002-RV-15.5-T22.24]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.5 Table 22 row 24 (Intrinsic functions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. EXPTEST.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 WS-E PIC 9.99.
000600 01 WS-ONE PIC 9.99.
000700 PROCEDURE DIVISION.
000800     COMPUTE WS-E ROUNDED = FUNCTION EXP(1)
000900     COMPUTE WS-ONE ROUNDED = FUNCTION EXP(0)
001000     DISPLAY WS-E
001100     DISPLAY WS-ONE
001200     STOP RUN.
