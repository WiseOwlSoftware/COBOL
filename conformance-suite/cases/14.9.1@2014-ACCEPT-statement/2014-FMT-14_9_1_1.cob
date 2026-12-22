      *>--- conformance-case
      *> id: 2014-FMT-14_9_1_1
      *> rules: [2014-FMT-14.9.1.1]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.1.1 (ACCEPT statement). An output test: the program
      *> must translate and run at 2014 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2014 r3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RF074.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D6 PIC 9(6) VALUE 0.
       01 D7 PIC 9(7) VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           ACCEPT D6 FROM DATE END-ACCEPT
           ACCEPT D7 FROM DAY YYYYDDD END-ACCEPT
           IF D6 > 0 DISPLAY "DATE OK" END-IF
           IF D7 > 2000000 DISPLAY "DAY OK" END-IF
           STOP RUN.
