      *>--- conformance-case
      *> id: 2002-AR-15_76_2-3-2
      *> rules: [2002-AR-15.76.2-3, 2014-AR-15.87.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.76.2 AR3 (TEST-NUMVAL-C function). A refusal: the rule
      *> forbids line 12 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL1664 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2002 w4 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TNCREF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET LOC-B IS NATIVE
           LOCALE LOC-A IS "en-US".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T PIC 9(2).
       PROCEDURE DIVISION.
           MOVE FUNCTION TEST-NUMVAL-C("1.5" LOCALE LOC-B) TO T
           DISPLAY "DONE"
           STOP RUN.
