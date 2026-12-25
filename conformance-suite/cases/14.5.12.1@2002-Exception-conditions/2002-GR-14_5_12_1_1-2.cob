      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_1-2
      *> rules: [2002-GR-14.5.12.1.1-2, 2014-GR-14.6.12.1.1-2,
      *>    GR-14.6.13.1.2-2]
      *> accept: {from: 2002}
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2002:14.5.12.1.1 (§2014:14.6.12.1.1, §2023:14.6.13.1.2): a
      *> declarative procedure does not complete normally if "Any
      *> directly or indirectly activated runtime element terminates
      *> the run unit." SUBP, which the declarative calls, only
      *> returns, so D1 completes normally, and after the nonfatal
      *> EC-OVERFLOW-STRING the main program goes on after STRING.
      *> Fails if every activation in a declarative counts as an
      *> abnormal completion: AFTER is then not displayed.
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
