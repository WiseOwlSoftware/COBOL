      *>--- conformance-case
      *> id: 2014-GR-13_18_15_3-1
      *> rules: [2014-GR-13.18.15.3-1]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.15.3 GR1 (CONSTANT RECORD clause). An output test:
      *> the program must translate and run at 2014 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r11 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> The FILLER phrase of the implied INITIALIZE: a VALUE-less FILLER
      *> takes its category default (edited zero, numeric zero).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CRFIL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CR CONSTANT RECORD.
          05 FILLER PIC ZZ9.99.
          05 FILLER PIC 9(3).
          05 FILLER PIC X(2).
          05 FILLER PIC 1(4).
          05 TV PIC Z9 OCCURS 3
             VALUE " 4" " 5" FROM (1).
          05 V1 PIC X(2) VALUE "OK".
          05 FILLER PIC X(2) VALUE "FV".
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "CR=[" CR "]".
           STOP RUN.
