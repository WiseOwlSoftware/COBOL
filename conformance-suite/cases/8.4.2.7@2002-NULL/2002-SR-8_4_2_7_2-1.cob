      *>--- conformance-case
      *> id: 2002-SR-8_4_2_7_2-1
      *> rules: [2002-SR-8.4.2.7.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.4.2.7.2 SR1 (NULL). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NULLSND.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-ITEM    PIC X(4) VALUE "ABCD".
       01  WS-PTR     USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET WS-PTR TO ADDRESS OF WS-ITEM
           IF WS-PTR NOT = NULL
               DISPLAY "PTR NOT NULL"
           ELSE
               DISPLAY "PTR NULL"
           END-IF
           SET WS-PTR TO NULL
           IF WS-PTR = NULL
               DISPLAY "PTR NULL"
           ELSE
               DISPLAY "PTR NOT NULL"
           END-IF
           STOP RUN.
