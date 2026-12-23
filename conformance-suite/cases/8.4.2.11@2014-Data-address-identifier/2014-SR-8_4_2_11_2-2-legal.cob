      *>--- conformance-case
      *> id: 2014-SR-8_4_2_11_2-2-legal
      *> rules: [2014-SR-8.4.2.11.2-2]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.4.2.11.2 SR2 (Data-address-identifier). An output test:
      *> the program must translate and run at 2014 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r6 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PSR2C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  O USAGE OBJECT REFERENCE.
       01  T-REC IS TYPEDEF STRONG.
           05 T-A PIC X(4).
       01  S TYPE T-REC.
       01  P USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF ADDRESS OF S NOT = NULL DISPLAY "OK".
           STOP RUN.
       END PROGRAM PSR2C.
