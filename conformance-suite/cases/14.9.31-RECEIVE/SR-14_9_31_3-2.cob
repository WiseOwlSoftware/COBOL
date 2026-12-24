      *>--- conformance-case
      *> id: SR-14_9_31_3-2
      *> rules: [SR-14.9.31.3-2]
      *> accept: {from: 2023}
      *> requires: [A.3-4]
      *> source-format: fixed
      *>---
      *> §2023:14.9.31.3 SR2 (RECEIVE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (corrected against the 2023 text, §2023:14.9.31.3 SR1) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RCVODO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 MSG-TAG USAGE MESSAGE-TAG.
       01 WS-FLAG PIC X VALUE 'N'.
       01 WS-LEN PIC 9.
       01 WS-RLEN PIC 9(4).
       01 WS-MSG.
          05 WS-CNT PIC 9.
          05 WS-ITEM PIC X OCCURS 1 TO 5 TIMES
                DEPENDING ON WS-CNT.
       01  WS-LEN-E PIC X.
       PROCEDURE DIVISION.
           MOVE 3 TO WS-CNT
           MOVE 'A' TO WS-ITEM (1)
           MOVE 'B' TO WS-ITEM (2)
           MOVE 'C' TO WS-ITEM (3)
           IF WS-FLAG = 'Y'
              RECEIVE FROM MSG-TAG GIVING WS-MSG WS-RLEN
           END-IF
           MOVE FUNCTION LENGTH (WS-MSG) TO WS-LEN
           MOVE WS-LEN TO WS-LEN-E
           DISPLAY WS-LEN-E
           DISPLAY WS-MSG
           STOP RUN.
