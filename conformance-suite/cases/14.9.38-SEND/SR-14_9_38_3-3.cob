      *>--- conformance-case
      *> id: SR-14_9_38_3-3
      *> rules: [SR-14.9.38.3-3]
      *> accept: {from: 2023}
      *> requires: [A.3-4]
      *> source-format: fixed
      *>---
      *> §2023:14.9.38.3 SR3 (SEND statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (corrected against the 2023 text, §2023:14.9.38.3 SR3) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SENDODO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 MSG-REC.
          05 MSG-COUNT PIC 9(2).
          05 MSG-ITEM PIC X(4) OCCURS 1 TO 5 TIMES
                DEPENDING ON MSG-COUNT.
       01 WS-TAG USAGE MESSAGE-TAG.
       01 DO-SEND PIC X VALUE "N".
       01 LEN-OUT PIC 99.
       01  LEN-OUT-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 3 TO MSG-COUNT
           MOVE "ABCD" TO MSG-ITEM (1)
           MOVE "EFGH" TO MSG-ITEM (2)
           MOVE "IJKL" TO MSG-ITEM (3)
           MOVE FUNCTION LENGTH (MSG-REC) TO LEN-OUT
           MOVE LEN-OUT TO LEN-OUT-E
           DISPLAY LEN-OUT-E
           DISPLAY MSG-ITEM (3)
           IF DO-SEND = "Y"
              SEND TO "SERVER" FROM MSG-REC
                 RETURNING WS-TAG
              END-SEND
           END-IF
           DISPLAY "DONE"
           STOP RUN.
