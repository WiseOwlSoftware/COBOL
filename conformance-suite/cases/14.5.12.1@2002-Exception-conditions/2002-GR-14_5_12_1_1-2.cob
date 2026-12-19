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
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> 14.5.12.1.1: a declarative ends abnormally only if a
      *> STOP/GOBACK/EXIT of this program runs in it or an activated
      *> element terminates the run unit; SUBP's GOBACK returns to D1;
      *> by scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 >>TURN EC-ALL CHECKING ON
000200 IDENTIFICATION DIVISION.
000300 PROGRAM-ID. MAINP.
000400 DATA DIVISION.
000500 WORKING-STORAGE SECTION.
000600 01 S PIC XX VALUE SPACES.
000700 PROCEDURE DIVISION.
000800 DECLARATIVES.
000900 D1 SECTION.
001000     USE AFTER EXCEPTION CONDITION EC-OVERFLOW-STRING.
001100 D1-P.
001200     DISPLAY "IN DECL"
001300     CALL "SUBP"
001400     DISPLAY "BACK IN DECL".
001500 END DECLARATIVES.
001600 MAIN-S SECTION.
001700 M1.
001800     DISPLAY "BEFORE"
001900     STRING "ABCD" DELIMITED BY SIZE INTO S
002000     DISPLAY "AFTER"
002100     STOP RUN.
002200 IDENTIFICATION DIVISION.
002300 PROGRAM-ID. SUBP.
002400 PROCEDURE DIVISION.
002500     DISPLAY "IN SUB"
002600     GOBACK.
002700 END PROGRAM SUBP.
002800 END PROGRAM MAINP.
