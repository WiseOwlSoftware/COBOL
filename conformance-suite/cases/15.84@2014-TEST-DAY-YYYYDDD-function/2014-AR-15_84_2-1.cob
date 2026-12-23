      *>--- conformance-case
      *> id: 2014-AR-15_84_2-1
      *> rules: [2014-AR-15.84.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.84.2 AR1 (TEST-DAY-YYYYDDD function). A refusal: the
      *> rule forbids line 10 of the program below, and WiseOwl refuses
      *> it at 2014 with COBOL1627 there; a compiler that accepts it
      *> fails. Placed from written and run by inventory-2014 r25 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ADJTDY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 F PIC 9(7)V9 VALUE 2004060.
       01 G PIC 9(7) VALUE 2004060.
       01 T PIC 9.
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE T = FUNCTION TEST-DAY-YYYYDDD(F)
           STOP RUN.
