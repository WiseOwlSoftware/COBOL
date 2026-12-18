      *>--- conformance-case
      *> id: 2002-GR-8_3_1_1_1-L5_2
      *> rules: [2002-GR-8.3.1.1.1-L5.2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.3.1.1.1 GRL5.2 (COBOL words). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. MAINPROG.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 WS-VAL PIC 9(3) VALUE 5.
000600 PROCEDURE DIVISION.
000700     CALL "SUBPROG" USING WS-VAL
000800     DISPLAY WS-VAL
000900     STOP RUN.
001000 END PROGRAM MAINPROG.
001100 IDENTIFICATION DIVISION.
001200 PROGRAM-ID. SubProg.
001300 DATA DIVISION.
001400 LINKAGE SECTION.
001500 01 LK-VAL PIC 9(3).
001600 PROCEDURE DIVISION USING LK-VAL.
001700     ADD 10 TO LK-VAL
001800     DISPLAY "IN SUBPROG"
001900     GOBACK.
002000 END PROGRAM SubProg.
