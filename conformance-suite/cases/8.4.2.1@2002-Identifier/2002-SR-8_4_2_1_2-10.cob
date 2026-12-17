      *>--- conformance-case
      *> id: 2002-SR-8_4_2_1_2-10
      *> rules: [2002-SR-8.4.2.1.2-10]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.4.2.1.2 SR10 (Identifier). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ADDRID.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-ITEM    PIC X(4) VALUE "ABCD".
       01  WS-PTR     USAGE POINTER.
       PROCEDURE DIVISION.
           SET WS-PTR TO ADDRESS OF WS-ITEM
           IF WS-PTR = ADDRESS OF WS-ITEM
               DISPLAY "SAME"
           ELSE
               DISPLAY "DIFFERENT"
           END-IF
           STOP RUN.
