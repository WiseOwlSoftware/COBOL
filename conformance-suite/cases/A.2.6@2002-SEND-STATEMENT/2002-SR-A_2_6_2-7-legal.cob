      *>--- conformance-case
      *> id: 2002-SR-A_2_6_2-7-legal
      *> rules: [2002-SR-A.2.6.2-7]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.2.6.2 SR7 (SEND statement). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. SENDFN.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 WS-MSG    PIC X(5) VALUE "hello".
000600 01 WS-FLAG   PIC X    VALUE "N".
000700 COMMUNICATION SECTION.
000800 CD OUT-CD FOR OUTPUT
000900     DESTINATION COUNT IS OUT-DC
001000     TEXT LENGTH IS OUT-TL
001100     STATUS KEY IS OUT-SK
001200     ERROR KEY IS OUT-EK
001300     SYMBOLIC DESTINATION IS OUT-SD.
001400 PROCEDURE DIVISION.
001500 MAIN-PARA.
001600     IF WS-FLAG = "Y"
001700         MOVE 1 TO OUT-DC
001800         MOVE 5 TO OUT-TL
001900         MOVE "TERM1" TO OUT-SD
002000         SEND OUT-CD FROM FUNCTION UPPER-CASE (WS-MSG)
002100             WITH EMI
002200     END-IF
002300     DISPLAY FUNCTION UPPER-CASE (WS-MSG)
002400     DISPLAY "SEND SKIPPED"
002500     STOP RUN.
