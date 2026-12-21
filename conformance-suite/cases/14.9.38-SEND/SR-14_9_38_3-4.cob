      *>--- conformance-case
      *> id: SR-14_9_38_3-4
      *> rules: [SR-14.9.38.3-4]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.38.3 SR4 (SEND statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (corrected against the 2023 text, §2023:14.9.38.3 SR4) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MSGTAGOK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-TAG-1 USAGE MESSAGE-TAG.
       01 WS-TAG-2 USAGE MESSAGE-TAG.
       01 WS-MSG PIC X(5) VALUE 'HELLO'.
       01 WS-FLAG PIC X(3) VALUE 'NO '.
       PROCEDURE DIVISION.
           IF WS-FLAG = 'YES'
               SEND TO 'SERVER1' FROM WS-MSG
                   RETURNING WS-TAG-1
               END-SEND
               SEND TO WS-TAG-2 FROM WS-MSG
               END-SEND
           END-IF
           DISPLAY 'MESSAGE-TAG OPERANDS ACCEPTED'
           STOP RUN.
