      *>--- conformance-case
      *> id: 2002-GR-14_5_2_1_2_2-p1
      *> rules: [2002-GR-14.5.2.1.2.2-p1, 2014-GR-14.6.2.1.2.2-p1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:14.5.2.1.2.2 p1 (Initial and last-used states of data).
      *> An output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. MAINPROG.
000300 PROCEDURE DIVISION.
000400     CALL "SUBPROG"
000500     CALL "SUBPROG"
000600     STOP RUN.
000700 IDENTIFICATION DIVISION.
000800 PROGRAM-ID. SUBPROG.
000900 DATA DIVISION.
001000 WORKING-STORAGE SECTION.
001100 01 CNT PIC 9 VALUE 0.
       01  CNT-E PIC X.
001200 PROCEDURE DIVISION.
001300     ADD 1 TO CNT
           MOVE CNT TO CNT-E
001400     DISPLAY CNT-E
001500     GOBACK.
001600 END PROGRAM SUBPROG.
001700 END PROGRAM MAINPROG.
