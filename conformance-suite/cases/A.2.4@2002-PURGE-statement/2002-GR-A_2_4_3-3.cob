      *>--- conformance-case
      *> id: 2002-GR-A_2_4_3-3
      *> rules: [2002-GR-A.2.4.3-3]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.2.4.3 GR3 (PURGE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. PURGEST.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01  WS-DUMMY            PIC X.
000600 COMMUNICATION SECTION.
000700 CD  OUT-CD FOR OUTPUT
000800     DESTINATION COUNT IS OUT-DEST-COUNT
000900     TEXT LENGTH IS OUT-TEXT-LEN
001000     STATUS KEY IS OUT-STATUS
001100     DESTINATION TABLE OCCURS 1 TIMES
001200     ERROR KEY IS OUT-ERROR
001300     SYMBOLIC DESTINATION IS OUT-DEST.
001400 PROCEDURE DIVISION.
001500 MAIN-PARA.
001600     MOVE 1 TO OUT-DEST-COUNT
001700     MOVE 0 TO OUT-TEXT-LEN
001800     MOVE "TERM1" TO OUT-DEST (1)
001900     MOVE "XX" TO OUT-STATUS
002000     PURGE OUT-CD
002100     IF OUT-STATUS NOT = "XX"
002200         DISPLAY "STATUS KEY UPDATED"
002300     ELSE
002400         DISPLAY "STATUS KEY NOT UPDATED"
002500     END-IF
002600     STOP RUN.
