      *>--- conformance-case
      *> id: 2002-GR-A_2_6_3-9
      *> rules: [2002-GR-A.2.6.3-9]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.2.6.3 GR9 (SEND statement). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test IMPLEMENTOR:
      *> GR9: content other than 1, 2, or 3 and identifier-1 not
      *> specified: an error is indicated by the value in the status key
      *> data item ... and no data is transferred; what the text leaves
      *> to the implementor, which this test does not show: SEND and the
      *> CD belong to the Annex A communication facility, which an
      *> implementation may omit. Where present, the MCS, its
      *> destinations and the status values it sets depend on the
      *> implementation. Also, any failure such as an unknown
      *> destination TERM1 would print ERROR anyway; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. SENDIND.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 WS-IND PIC 9 VALUE 0.
000600 01 WS-GO  PIC 9 VALUE 0.
000700 COMMUNICATION SECTION.
000800 CD OUT-CD FOR OUTPUT
000900     DESTINATION COUNT IS OUT-DC
001000     TEXT LENGTH IS OUT-TL
001100     STATUS KEY IS OUT-SK
001200     DESTINATION TABLE OCCURS 1 TIMES
001300     ERROR KEY IS OUT-EK
001400     SYMBOLIC DESTINATION IS OUT-SD.
001500 PROCEDURE DIVISION.
001600 MAIN-PARA.
001700     IF WS-GO = 1
001800         MOVE 1 TO OUT-DC
001900         MOVE 0 TO OUT-TL
002000         MOVE "TERM1" TO OUT-SD (1)
002100         SEND OUT-CD WITH WS-IND
002200     END-IF
002300     DISPLAY "COMPILED"
002400     STOP RUN.
