      *>--- conformance-case
      *> id: 2002-GR-8_3_1_1_1-L5_2
      *> rules: [2002-GR-8.3.1.1.1-L5.2, 2014-GR-8.3.1.1.1-L5.2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:8.3.1.1.1 GRL5.2 (COBOL words). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> GRL5.2 a): with the COBOL call convention implied, the CALL
      *> program-name is treated as a COBOL word, so "SUBPROG" names
      *> SubProg; but DISPLAY WS-VAL shows an unedited numeric; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. MAINPROG.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 WS-VAL PIC 9(3) VALUE 5.
000600 PROCEDURE DIVISION.
000700     CALL "SUBPROG" USING WS-VAL
000800     IF WS-VAL = 15
000900         DISPLAY "VAL 15"
001000     ELSE
001100         DISPLAY "VAL WRONG"
001200     END-IF
001300     STOP RUN.
001400 END PROGRAM MAINPROG.
001500 IDENTIFICATION DIVISION.
001600 PROGRAM-ID. SubProg.
001700 DATA DIVISION.
001800 LINKAGE SECTION.
001900 01 LK-VAL PIC 9(3).
002000 PROCEDURE DIVISION USING LK-VAL.
002100     ADD 10 TO LK-VAL
002200     DISPLAY "IN SUBPROG"
002300     GOBACK.
002400 END PROGRAM SubProg.
