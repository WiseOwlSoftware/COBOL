      *>--- conformance-case
      *> id: SR-8_4_3_11_3-2
      *> rules: [SR-8.4.3.11.3-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.4.3.11.3 SR2 (Data-address-identifier). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ADDRTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-GRP.
          05 WS-ITEM PIC X(5) VALUE "HELLO".
       01 WS-PTR USAGE POINTER.
       01 WS-BASED PIC X(5) BASED.
       PROCEDURE DIVISION.
           SET WS-PTR TO ADDRESS OF WS-ITEM
           SET ADDRESS OF WS-BASED TO WS-PTR
           DISPLAY WS-BASED
           MOVE "WORLD" TO WS-BASED
           DISPLAY WS-ITEM
           IF WS-PTR = ADDRESS OF WS-ITEM
              DISPLAY "SAME"
           ELSE
              DISPLAY "DIFFERENT"
           END-IF
           STOP RUN.
