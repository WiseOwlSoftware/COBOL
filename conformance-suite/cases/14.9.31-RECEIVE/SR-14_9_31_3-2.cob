      *>--- conformance-case
      *> id: SR-14_9_31_3-2
      *> rules: [SR-14.9.31.3-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.31.3 SR2 (RECEIVE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RCVODO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 MSG-TAG USAGE MESSAGE-TAG.
       01 WS-FLAG PIC X VALUE 'N'.
       01 WS-LEN PIC 9.
       01 WS-MSG.
          05 WS-CNT PIC 9.
          05 WS-ITEM PIC X OCCURS 1 TO 5 TIMES
                DEPENDING ON WS-CNT.
       PROCEDURE DIVISION.
           MOVE 3 TO WS-CNT
           MOVE 'A' TO WS-ITEM (1)
           MOVE 'B' TO WS-ITEM (2)
           MOVE 'C' TO WS-ITEM (3)
           IF WS-FLAG = 'Y'
              RECEIVE MSG-TAG MESSAGE INTO WS-MSG
           END-IF
           MOVE FUNCTION LENGTH (WS-MSG) TO WS-LEN
           DISPLAY WS-LEN
           DISPLAY WS-MSG
           STOP RUN.
