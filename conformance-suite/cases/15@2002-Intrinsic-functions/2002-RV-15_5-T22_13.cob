      *>--- conformance-case
      *> id: 2002-RV-15_5-T22_13
      *> rules: [2002-RV-15.5-T22.13]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.5 Table 22 row 13 (Intrinsic functions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. DTYMD.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 WS-LOW PIC 9(6).
       01  WS-LOW-E PIC ZZZZZ9.
000600 PROCEDURE DIVISION.
000700     COMPUTE WS-LOW = FUNCTION MOD
000800         (FUNCTION DATE-TO-YYYYMMDD (850615, 50, 1950),
000900          1000000)
           MOVE WS-LOW TO WS-LOW-E
001000     DISPLAY WS-LOW-E
001100     STOP RUN.
