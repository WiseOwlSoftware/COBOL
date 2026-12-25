      *>--- conformance-case
      *> id: 2002-FMT-15_79_1-legal
      *> rules: [2002-FMT-15.79.1, 2014-RV-15.4.1-p5, 2014-FMT-15.91.1,
      *>    2002-RV-15.3.1-p5]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:15.79.1 (VARIANCE function). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. VARTEST.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 R PIC 9.99.
000600 01 T.
000700    05 V PIC 9 OCCURS 3 TIMES.
000800 PROCEDURE DIVISION.
000900     COMPUTE R ROUNDED = FUNCTION VARIANCE (2 4 4 4 5 5 7 9)
001000     DISPLAY R
001100     COMPUTE R ROUNDED = FUNCTION VARIANCE (7)
001200     DISPLAY R
001300     MOVE 1 TO V (1)
001400     MOVE 2 TO V (2)
001500     MOVE 6 TO V (3)
001600     COMPUTE R ROUNDED = FUNCTION VARIANCE (V (ALL))
001700     DISPLAY R
001800     STOP RUN.
