      *>--- conformance-case
      *> id: SR-8_4_3_11_3-6
      *> rules: [SR-8.4.3.11.3-6]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.4.3.11.3 SR6 (Data-address-identifier). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:8.4.3.11.3 SR6) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DADDR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-GRP.
          05 WS-A PIC X(5) VALUE "HELLO".
          05 WS-TAB PIC X(5) OCCURS 2 TIMES.
       01 WS-PTR USAGE POINTER.
       01 BX PIC X(5) BASED.
       PROCEDURE DIVISION.
           MOVE "WORLD" TO WS-TAB(2)
           SET ADDRESS OF BX TO ADDRESS OF WS-A
           DISPLAY BX
           SET WS-PTR TO ADDRESS OF WS-TAB(2)
           SET ADDRESS OF BX TO WS-PTR
           DISPLAY BX
           STOP RUN.
