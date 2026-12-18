      *>--- conformance-case
      *> id: 2002-GR-A_2_6_3-9
      *> rules: [2002-GR-A.2.6.3-9]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:A.2.6.3 GR9 (SEND statement). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. SENDIND.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 WS-IND PIC 9 VALUE 0.
000600 COMMUNICATION SECTION.
000700 CD OUT-CD FOR OUTPUT
000800     DESTINATION COUNT IS OUT-DC
000900     TEXT LENGTH IS OUT-TL
001000     STATUS KEY IS OUT-SK
001100     DESTINATION TABLE OCCURS 1 TIMES
001200     ERROR KEY IS OUT-EK
001300     SYMBOLIC DESTINATION IS OUT-SD.
001400 PROCEDURE DIVISION.
001500 MAIN-PARA.
001600     MOVE 1 TO OUT-DC
001700     MOVE 0 TO OUT-TL
001800     MOVE "TERM1" TO OUT-SD (1)
001900     SEND OUT-CD WITH WS-IND
002000     IF OUT-SK = "00"
002100         DISPLAY "NO ERROR"
002200     ELSE
002300         DISPLAY "ERROR"
002400     END-IF
002500     STOP RUN.
