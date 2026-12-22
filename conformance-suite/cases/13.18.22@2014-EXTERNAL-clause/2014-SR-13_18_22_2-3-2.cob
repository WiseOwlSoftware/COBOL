      *>--- conformance-case
      *> id: 2014-SR-13_18_22_2-3-2
      *> rules: [2014-SR-13.18.22.2-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.22.2 SR3 (EXTERNAL clause). A refusal: the rule
      *> forbids line 5 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL2156 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r11 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LITNUM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC X(3) IS EXTERNAL AS 12.
       PROCEDURE DIVISION.
           MOVE "abc" TO R
           DISPLAY R
           STOP RUN.
