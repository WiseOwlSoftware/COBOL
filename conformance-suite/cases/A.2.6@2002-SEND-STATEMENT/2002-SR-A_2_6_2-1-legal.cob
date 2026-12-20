      *>--- conformance-case
      *> id: 2002-SR-A_2_6_2-1-legal
      *> rules: [2002-SR-A.2.6.2-1]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.2.6.2 SR1 (SEND statement). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. SENDCD.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 WS-FLAG PIC X VALUE "N".
000600 01 WS-MSG PIC X(5) VALUE "HELLO".
000700 COMMUNICATION SECTION.
000800 CD OUT-CD FOR OUTPUT
000900     DESTINATION COUNT IS OUT-COUNT
001000     TEXT LENGTH IS OUT-LEN
001100     STATUS KEY IS OUT-STATUS
001200     SYMBOLIC DESTINATION IS OUT-DEST.
001300 PROCEDURE DIVISION.
001400 MAIN-PARA.
001500     DISPLAY "BEGIN"
001600     IF WS-FLAG = "Y"
001700         PERFORM SEND-PARA
001800     END-IF
001900     DISPLAY "END"
002000     STOP RUN.
002100 SEND-PARA.
002200     MOVE 1 TO OUT-COUNT
002300     MOVE 5 TO OUT-LEN
002400     MOVE "TERM1" TO OUT-DEST
002500     SEND OUT-CD FROM WS-MSG WITH EMI.
