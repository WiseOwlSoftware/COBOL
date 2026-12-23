      *>--- conformance-case
      *> id: 2014-AR-15_48_2-1
      *> rules: [2014-AR-15.48.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.48.2 AR1 (LOCALE-DATE function). A refusal: the rule
      *> forbids line 9 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1627 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r24 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCNEG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(9).
       01 B PIC X(8) VALUE "19950215".
       01 R PIC X(40).
       PROCEDURE DIVISION.
           MOVE FUNCTION LOCALE-DATE (A) TO R
           STOP RUN.
