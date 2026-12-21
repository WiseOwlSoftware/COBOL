      *>--- conformance-case
      *> id: SR-8_4_3_1_3-10
      *> rules: [SR-8.4.3.1.3-10]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.4.3.1.3 SR10 (Identifier). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ADDRTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-DATA PIC X(5) VALUE "HELLO".
       01 WS-PTR USAGE POINTER.
       01 LK-DATA PIC X(5) BASED.
       PROCEDURE DIVISION.
           SET WS-PTR TO ADDRESS OF WS-DATA
           IF WS-PTR = ADDRESS OF WS-DATA
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "NOT EQUAL"
           END-IF
           SET ADDRESS OF LK-DATA TO WS-PTR
           DISPLAY LK-DATA
           MOVE "WORLD" TO LK-DATA
           DISPLAY WS-DATA
           STOP RUN.
