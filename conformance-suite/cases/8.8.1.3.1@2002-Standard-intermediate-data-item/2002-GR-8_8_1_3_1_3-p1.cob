      *>--- conformance-case
      *> id: 2002-GR-8_8_1_3_1_3-p1
      *> rules: [2002-GR-8.8.1.3.1.3-p1, 2014-GR-8.8.1.3.1.3.1-p1,
      *>    2014-GR-8.8.1.3.1.3.4-3, 2014-GR-11.9.4.2-2,
      *>    2014-GR-11.9.9.2-2]
      *> accept: [2002, 2014]
      *> requires: [arithmetic-standard-2002]
      *> source-format: fixed
      *>---
      *> §2002:8.8.1.3.1.3 p1 (Standard intermediate data item). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test WRONG: 8.8.1.3.1.3 p1: rounded to 31 digits as for ROUNDED
      *> when moved to a resultant without ROUNDED; 2/3 gives
      *> .6666666666666666666666666666667. But X, Y are DISPLAYed
      *> unedited; by scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. SIDRND.
000300 OPTIONS.
000400     ARITHMETIC IS STANDARD.
000500 DATA DIVISION.
000600 WORKING-STORAGE SECTION.
000700 01  X PIC V9(31).
000800 01  Y PIC V9(31).
000900 01  E PIC .9(31).
001000 PROCEDURE DIVISION.
001100     COMPUTE X = 2 / 3.
001200     COMPUTE Y = 5 / 9.
001300     MOVE X TO E.
001400     DISPLAY E.
001500     MOVE Y TO E.
001600     DISPLAY E.
001700     STOP RUN.
