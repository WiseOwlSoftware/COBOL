      *>--- conformance-case
      *> id: SR-14_9_38_3-1
      *> rules: [SR-14.9.38.3-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.38.3 SR1 (SEND statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (corrected against the 2023 text, §2023:14.9.38.3 SR1) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SNDLIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-FLAG    PIC X VALUE 'N'.
       01  WS-MSG     PIC X(5) VALUE 'HELLO'.
       01  WS-TAG     USAGE MESSAGE-TAG.
       PROCEDURE DIVISION.
           IF WS-FLAG = 'Y'
               SEND TO 'QUEUE1' FROM WS-MSG
                   RETURNING WS-TAG
               END-SEND
           END-IF
           DISPLAY 'SEND NOT EXECUTED'
           DISPLAY WS-MSG
           STOP RUN.
