      *>--- conformance-case
      *> id: GR-14_9_36_4-4
      *> rules: [GR-14.9.36.4-4, GR-14.9.36.4-6, GR-9.1.18.4-p1]
      *> accept: {from: 2023}
      *> requires: [A.3-6, A.4.3]
      *> source-format: fixed
      *>---
      *> §2023:14.9.36.4 GR4 (ROLLBACK statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:14.9.36.4 GR4) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. MAINP.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01  EXT-D PIC X EXTERNAL.
000600 PROCEDURE DIVISION.
000700     MOVE "A" TO EXT-D
000800     CALL "SUBP"
000900     COMMIT
001000     MOVE "B" TO EXT-D
001100     CANCEL "SUBP"
001200     ROLLBACK
001300     DISPLAY EXT-D
001400     CALL "SUBP"
001500     COMMIT
001600     MOVE "C" TO EXT-D
001700     ROLLBACK
001800     DISPLAY EXT-D
001900     STOP RUN.
002000 END PROGRAM MAINP.
002100 IDENTIFICATION DIVISION.
002200 PROGRAM-ID. SUBP.
002300 ENVIRONMENT DIVISION.
002400 INPUT-OUTPUT SECTION.
002500 I-O-CONTROL.
002600     APPLY COMMIT ON EXT-D.
002700 DATA DIVISION.
002800 WORKING-STORAGE SECTION.
002900 01  EXT-D PIC X EXTERNAL.
003000 PROCEDURE DIVISION.
003100     GOBACK.
003200 END PROGRAM SUBP.
