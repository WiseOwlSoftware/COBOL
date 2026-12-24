      *>--- conformance-case
      *> id: 2014-SR-8_4_2_11_2-7-legal
      *> rules: [2014-SR-8.4.2.11.2-7]
      *> accept: [2014]
      *> requires: [2014-A.4.3, 2014-A.4.4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.4.2.11.2 SR7 (Data-address-identifier). An output test:
      *> the program must translate and run at 2014 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r6 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PSR7E.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  DR.
           05 D1 PIC X DYNAMIC LENGTH.
           05 D2 PIC X(4).
       01  DT.
           05 TE PIC X(4) OCCURS DYNAMIC CAPACITY IN TC.
       01  GT.
           05 TG OCCURS DYNAMIC CAPACITY IN TGC.
              10 TG-A PIC X(4).
       01  F1 PIC X(4).
       01  P USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET P TO ADDRESS OF F1
           SET P TO ADDRESS OF DR
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM PSR7E.
