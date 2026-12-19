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
      *> 1 (kb/Work PB7257), its verdict on the earlier test WEAK:
      *> 14.5.12.1.2 GR2: if the declarative for a fatal condition
      *> completes normally, the run unit is terminated abnormally, so
      *> nothing after CALL "SUBP" can print anyway; by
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
001500     CALL "SUBP"
001600     DISPLAY "BACK IN DECL".
001700 END DECLARATIVES.
001800 MAIN-S SECTION.
001900 M1.
002000     DISPLAY "BEFORE"
002100     MOVE "A" TO E (I)
002200     DISPLAY "AFTER"
002300     STOP RUN.
002400 IDENTIFICATION DIVISION.
002500 PROGRAM-ID. SUBP.
002600 PROCEDURE DIVISION.
002700     DISPLAY "IN SUB"
002800     GOBACK.
002900 END PROGRAM SUBP.
003000 END PROGRAM MAINP.
