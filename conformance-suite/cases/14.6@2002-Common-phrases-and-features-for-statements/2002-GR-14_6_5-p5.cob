      *>--- conformance-case
      *> id: 2002-GR-14_6_5-p5
      *> rules: [2002-GR-14.6.5-p5, 2014-GR-14.7.5-p5]
      *> accept: [2002, 2014]
      *> requires: [2014-A.3-40]
      *> source-format: fixed
      *>---
      *> §2002:14.6.5 p5 (Common phrases and features for statements).
      *> An output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test IMPLEMENTOR: 14.6.5 p5: with no SIZE ERROR phrase, the
      *> level-3 EC-SIZE for the last implied statement that raised a
      *> size error is set to exist after all of the implied statements
      *> are completed; what the text leaves to the implementor, which
      *> this test does not show: GRL2.1/2.2 keep a resultant
      *> 'unchanged' only when the SIZE ERROR phrase is specified. With
      *> no phrase, 14.6.4 leaves the overflowed resultant's value open,
      *> so B's 7 is not required; by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       >>TURN EC-SIZE CHECKING ON
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. CORRSZ.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 SRC.
000600    05 A PIC 9 VALUE 1.
000700    05 B PIC 9 VALUE 5.
000800    05 C PIC 9 VALUE 2.
000900 01 DST.
001000    05 A PIC 9 VALUE 3.
001100    05 B PIC 9 VALUE 7.
001200    05 C PIC 9 VALUE 4.
001250 01 ED PIC Z9.
001300 PROCEDURE DIVISION.
001400 DECLARATIVES.
001500 SZ SECTION.
001600     USE AFTER EXCEPTION CONDITION EC-SIZE.
001700 SZ-1.
001800     MOVE A OF DST TO ED.
001810     DISPLAY "A=" ED.
001900     MOVE C OF DST TO ED.
001910     DISPLAY "C=" ED.
002000     STOP RUN.
002100 END DECLARATIVES.
002200 MAIN SECTION.
002300 M-1.
002400     ADD CORRESPONDING SRC TO DST.
002500     DISPLAY "NO EXCEPTION".
002600     STOP RUN.
