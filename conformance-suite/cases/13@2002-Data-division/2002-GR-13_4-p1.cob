      *>--- conformance-case
      *> id: 2002-GR-13_4-p1
      *> rules: [2002-GR-13.4-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.4 p1 (Data division). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. MAINP.
000300 PROCEDURE DIVISION.
000400     CALL "SUBP"
000500     CALL "SUBP"
000600     STOP RUN.
000700 IDENTIFICATION DIVISION.
000800 PROGRAM-ID. SUBP.
000900 DATA DIVISION.
001000 WORKING-STORAGE SECTION.
001100 01  CNT PIC 9 VALUE 0.
       01  CNT-E PIC X.
001200 PROCEDURE DIVISION.
001300     ADD 1 TO CNT
           MOVE CNT TO CNT-E
001400     DISPLAY CNT-E
001500     EXIT PROGRAM.
001600 END PROGRAM SUBP.
001700 END PROGRAM MAINP.
