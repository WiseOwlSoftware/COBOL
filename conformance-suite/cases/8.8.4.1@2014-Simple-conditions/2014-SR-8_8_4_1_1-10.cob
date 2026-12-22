      *>--- conformance-case
      *> id: 2014-SR-8_8_4_1_1-10
      *> rules: [2014-SR-8.8.4.1.1-10]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.8.4.1.1 SR10 (Simple conditions). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r7 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R10P.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P1 USAGE PROGRAM-POINTER.
       01 P2 USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION.
           IF P1 = P2 DISPLAY "EQUAL" ELSE DISPLAY "DIFFERENT" END-IF
           SET P1 TO ADDRESS OF PROGRAM "R10P"
           IF P1 = P2 DISPLAY "EQUAL" ELSE DISPLAY "DIFFERENT" END-IF
           SET P2 TO ADDRESS OF PROGRAM "R10P"
           IF P1 = P2 DISPLAY "EQUAL" ELSE DISPLAY "DIFFERENT" END-IF
           STOP RUN.
