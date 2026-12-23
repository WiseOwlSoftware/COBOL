      *>--- conformance-case
      *> id: 2002-FMT-15_70_1
      *> rules: [2002-FMT-15.70.1, 2014-FMT-15.80.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.70.1 (STANDARD-DEVIATION function). A refusal: the
      *> rule forbids line 7 of the program below, and WiseOwl refuses
      *> it at 2002 with COBOL1504 there; a compiler that accepts it
      *> fails. Placed from written and run by inventory-2002 w4 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. Z0.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 9(3).
       PROCEDURE DIVISION.
           COMPUTE R = FUNCTION STANDARD-DEVIATION ()
           DISPLAY R
           STOP RUN.
