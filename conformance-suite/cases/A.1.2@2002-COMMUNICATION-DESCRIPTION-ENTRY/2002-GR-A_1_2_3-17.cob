      *>--- conformance-case
      *> id: 2002-GR-A_1_2_3-17
      *> rules: [2002-GR-A.1.2.3-17]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.1.2.3 GR17 (Communication description entry). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. CDDEST.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 WS-MSG PIC X(10) VALUE "HELLO".
000600 COMMUNICATION SECTION.
000700 CD OUT-CD FOR OUTPUT
000800     DESTINATION COUNT IS OUT-COUNT
000900     TEXT LENGTH IS OUT-LEN
001000     STATUS KEY IS OUT-STATUS
001100     DESTINATION TABLE OCCURS 3 TIMES
001200     ERROR KEY IS OUT-ERR
001300     SYMBOLIC DESTINATION IS OUT-DEST.
001400 PROCEDURE DIVISION.
001500 MAIN-PARA.
001600     MOVE "ALPHA" TO OUT-DEST (1)
001700     MOVE 10 TO OUT-LEN
001800     MOVE 0 TO OUT-COUNT
001900     SEND OUT-CD FROM WS-MSG WITH EMI
002000     IF OUT-STATUS = "00"
002100         DISPLAY "NO ERROR"
002200     ELSE
002300         DISPLAY "ERROR INDICATED"
002400     END-IF
002500     STOP RUN.
