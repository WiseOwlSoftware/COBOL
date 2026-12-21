      *>--- conformance-case
      *> id: SR-14_9_31_3-1
      *> rules: [SR-14.9.31.3-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.31.3 SR1 (RECEIVE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (corrected against the 2023 text, §2023:14.9.31.3 SR1) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MSGTAG01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 MSG-TAG-1 USAGE MESSAGE-TAG.
       01 WS-MSG PIC X(20).
       01 WS-LEN PIC 9(4).
       01 WS-FLAG PIC X VALUE "N".
       PROCEDURE DIVISION.
           IF WS-FLAG = "Y"
               RECEIVE FROM MSG-TAG-1 GIVING WS-MSG WS-LEN
               END-RECEIVE
           END-IF
           DISPLAY "RECEIVE NAMES MESSAGE-TAG ITEM"
           STOP RUN.
