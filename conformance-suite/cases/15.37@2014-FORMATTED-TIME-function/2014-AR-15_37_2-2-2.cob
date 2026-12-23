      *>--- conformance-case
      *> id: 2014-AR-15_37_2-2-2
      *> rules: [2014-AR-15.37.2-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.37.2 AR2 (FORMATTED-TIME function). A refusal: the
      *> rule forbids line 8 of the program below, and WiseOwl refuses
      *> it at 2014 with COBOL1631 there; a compiler that accepts it
      *> fails. Placed from written and run by inventory-2014 r23 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DRFTKIND.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC X(40).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION FORMATTED-TIME ("YYYYMMDDThhmmss" 0)
               TO R.
           DISPLAY "OK".
           STOP RUN.
