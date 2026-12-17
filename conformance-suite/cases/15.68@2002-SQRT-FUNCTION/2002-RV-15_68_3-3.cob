      *>--- conformance-case
      *> id: 2002-RV-15_68_3-3
      *> rules: [2002-RV-15.68.3-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.68.3 RV3 (SQRT function). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. SQRTT.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 R PIC S9V9.
000600 01 E PIC +9.9.
000700 PROCEDURE DIVISION.
000800     COMPUTE R ROUNDED = FUNCTION SQRT(16).
000900     MOVE R TO E.
001000     DISPLAY E.
001100     COMPUTE R ROUNDED = FUNCTION SQRT(2.25).
001200     MOVE R TO E.
001300     DISPLAY E.
001400     STOP RUN.
