      *>--- conformance-case
      *> id: 2014-SR-8_4_2_11_2-4-legal
      *> rules: [2014-SR-8.4.2.11.2-4]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.4.2.11.2 SR4 (Data-address-identifier). An output test:
      *> the program must translate and run at 2014 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r6 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PSR4D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  BR.
           05 B1 PIC 1(3) USAGE BIT.
           05 B2 PIC 1(5) USAGE BIT.
       01  BT.
           05 BX PIC 1(8) USAGE BIT OCCURS 3.
       01  I PIC 9 VALUE 1.
       01  P USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET P TO ADDRESS OF B1
           SET P TO ADDRESS OF BX(1 + 1)
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM PSR4D.
