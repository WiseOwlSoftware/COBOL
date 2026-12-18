      *>--- conformance-case
      *> id: 2002-SR-8_4_2_11_2-5
      *> rules: [2002-SR-8.4.2.11.2-5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.4.2.11.2 SR5 (Data-address-identifier). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ADDROF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(5) VALUE "HELLO".
       01 WS-B PIC X(5) VALUE "WORLD".
       01 PTR USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET PTR TO ADDRESS OF WS-A
           IF PTR = ADDRESS OF WS-A
               DISPLAY "SAME-A"
           ELSE
               DISPLAY "DIFF-A"
           END-IF
           IF PTR = ADDRESS OF WS-B
               DISPLAY "SAME-B"
           ELSE
               DISPLAY "DIFF-B"
           END-IF
           IF PTR NOT = NULL
               DISPLAY "NOT-NULL"
           ELSE
               DISPLAY "NULL"
           END-IF
           STOP RUN.
