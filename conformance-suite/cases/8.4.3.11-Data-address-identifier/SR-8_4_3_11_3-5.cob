      *>--- conformance-case
      *> id: SR-8_4_3_11_3-5
      *> rules: [SR-8.4.3.11.3-5]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.4.3.11.3 SR5 (Data-address-identifier). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DATADDR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-ITEM PIC X(5) VALUE "HELLO".
       01 WS-PTR USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET WS-PTR TO NULL
           SET WS-PTR TO ADDRESS OF WS-ITEM
           IF WS-PTR = ADDRESS OF WS-ITEM
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "NOT EQUAL"
           END-IF
           IF WS-PTR NOT = NULL
               DISPLAY "NOT NULL"
           ELSE
               DISPLAY "NULL"
           END-IF
           STOP RUN.
