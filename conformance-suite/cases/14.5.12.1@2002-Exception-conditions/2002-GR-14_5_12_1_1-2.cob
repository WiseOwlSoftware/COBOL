      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_1-2
      *> rules: [2002-GR-14.5.12.1.1-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.12.1.1 GR2 (Exception conditions). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WEAK: Fatal
      *> EC with checking enabled and no declarative: 14.5.12.1.2 GR4
      *> 'execution of the run unit is terminated abnormally' decides
      *> BEFORE alone; no runtime element is activated; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 >>TURN EC-ALL CHECKING ON
000200 IDENTIFICATION DIVISION.
000300 PROGRAM-ID. MAINP.
000400 DATA DIVISION.
000500 WORKING-STORAGE SECTION.
000600 01 T.
000700    05 E PIC X OCCURS 3 TIMES.
000800 01 I PIC 9 VALUE 5.
000900 PROCEDURE DIVISION.
001000 DECLARATIVES.
001100 D1 SECTION.
001200     USE AFTER EXCEPTION CONDITION EC-BOUND-SUBSCRIPT.
001300 D1-P.
001400     DISPLAY "IN DECL"
001500     CALL "SUBP".
001600 END DECLARATIVES.
001700 MAIN-S SECTION.
001800 M1.
001900     DISPLAY "BEFORE"
002000     MOVE "A" TO E (I)
002100     DISPLAY "AFTER"
002200     STOP RUN.
002300 IDENTIFICATION DIVISION.
002400 PROGRAM-ID. SUBP.
002500 PROCEDURE DIVISION.
002600     DISPLAY "IN SUB"
002700     GOBACK.
002800 END PROGRAM SUBP.
002900 END PROGRAM MAINP.
