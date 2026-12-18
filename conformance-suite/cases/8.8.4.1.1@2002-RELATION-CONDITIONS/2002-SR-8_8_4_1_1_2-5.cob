      *>--- conformance-case
      *> id: 2002-SR-8_8_4_1_1_2-5
      *> rules: [2002-SR-8.8.4.1.1.2-5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.8.4.1.1.2 SR5 (Relation conditions). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PTRREL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-ITEM      PIC X(4) VALUE "ABCD".
       01  WS-OTHER     PIC X(4) VALUE "WXYZ".
       01  PTR-A        USAGE POINTER.
       01  PTR-B        USAGE POINTER.
       01  PTR-C        USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET PTR-A TO ADDRESS OF WS-ITEM
           SET PTR-B TO ADDRESS OF WS-ITEM
           SET PTR-C TO NULL
           IF PTR-A = PTR-B
               DISPLAY "A EQUALS B"
           ELSE
               DISPLAY "A NOT EQUAL B"
           END-IF
           IF PTR-A NOT = PTR-C
               DISPLAY "A NOT EQUAL C"
           ELSE
               DISPLAY "A EQUALS C"
           END-IF
           SET PTR-B TO ADDRESS OF WS-OTHER
           IF PTR-A = PTR-B
               DISPLAY "A EQUALS B2"
           ELSE
               DISPLAY "A NOT EQUAL B2"
           END-IF
           STOP RUN.
