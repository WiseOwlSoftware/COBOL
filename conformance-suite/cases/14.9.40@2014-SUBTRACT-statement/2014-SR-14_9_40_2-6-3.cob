      *>--- conformance-case
      *> id: 2014-SR-14_9_40_2-6-3
      *> rules: [2014-SR-14.9.40.2-6]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.40.2 SR6 (SUBTRACT statement). A refusal: the rule
      *> forbids line 10 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1757 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r21 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SC7.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E PIC 9 VALUE 1.
       01 G2.
          05 E PIC 9 VALUE 5.
       PROCEDURE DIVISION.
      * violating line
           SUBTRACT CORRESPONDING E OF G2 FROM G2.
           STOP RUN.
