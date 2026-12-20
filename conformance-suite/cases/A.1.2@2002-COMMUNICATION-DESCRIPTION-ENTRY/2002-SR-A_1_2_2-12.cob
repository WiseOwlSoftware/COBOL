      *>--- conformance-case
      *> id: 2002-SR-A_1_2_2-12
      *> rules: [2002-SR-A.1.2.2-12]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.1.2.2 SR12 (Communication description entry). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. CDTAB.
000300 DATA DIVISION.
000400 COMMUNICATION SECTION.
000500 CD OUT-CD FOR OUTPUT
000600     DESTINATION COUNT IS DEST-CNT
000700     TEXT LENGTH IS TXT-LEN
000800     STATUS KEY IS STAT-KEY
000900     DESTINATION TABLE OCCURS 2 TIMES
001000     ERROR KEY IS ERR-KEY
001100     SYMBOLIC DESTINATION IS SYM-DEST.
001200 PROCEDURE DIVISION.
001300 MAIN-PARA.
001400     MOVE "TERMA" TO SYM-DEST (1).
001500     MOVE "TERMB" TO SYM-DEST (2).
001600     MOVE "0" TO ERR-KEY (1).
001700     MOVE "1" TO ERR-KEY (2).
001800     DISPLAY "[" SYM-DEST (1) "]" ERR-KEY (1).
001900     DISPLAY "[" SYM-DEST (2) "]" ERR-KEY (2).
002000     STOP RUN.
