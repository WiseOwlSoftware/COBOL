      *>--- conformance-case
      *> id: 2014-SR-8_4_2_11_2-3-legal
      *> rules: [2014-SR-8.4.2.11.2-3]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.4.2.11.2 SR3 (Data-address-identifier). An output test:
      *> the program must translate and run at 2014 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r6 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PSR3C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  CR CONSTANT RECORD.
           05 CR-A PIC X(4) VALUE "ABCD".
       01  OR1.
           05 OR-A PIC X(4).
       01  P USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET P TO ADDRESS OF OR1
           SET P TO ADDRESS OF OR-A
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM PSR3C.
