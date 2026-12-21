      *>--- conformance-case
      *> id: GR-11_10_4-5
      *> rules: [GR-11.10.4-5]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:11.10.4 GR5 (PROGRAM-ID paragraph). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:11.10.4 GR5) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. MAINP.
000300 PROCEDURE DIVISION.
000400     CALL "SUBP"
000500     CALL "SUBP"
000600     CALL "SUBQ"
000700     CALL "SUBQ"
000800     STOP RUN.
000900 IDENTIFICATION DIVISION.
001000 PROGRAM-ID. SUBP IS INITIAL.
001100 DATA DIVISION.
001200 WORKING-STORAGE SECTION.
001300 01 CNT PIC 9 VALUE 0.
       01  CNT-E PIC X.
001400 PROCEDURE DIVISION.
001500     ADD 1 TO CNT
           MOVE CNT TO CNT-E
001600     DISPLAY CNT-E
001700     GOBACK.
001800 END PROGRAM SUBP.
001900 IDENTIFICATION DIVISION.
002000 PROGRAM-ID. SUBQ.
002100 DATA DIVISION.
002200 WORKING-STORAGE SECTION.
002300 01 CNT PIC 9 VALUE 0.
       01  CNT-E PIC X.
002400 PROCEDURE DIVISION.
002500     ADD 1 TO CNT
           MOVE CNT TO CNT-E
002600     DISPLAY CNT-E
002700     GOBACK.
002800 END PROGRAM SUBQ.
002900 END PROGRAM MAINP.
