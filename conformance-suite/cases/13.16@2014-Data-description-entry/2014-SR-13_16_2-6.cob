      *>--- conformance-case
      *> id: 2014-SR-13_16_2-6
      *> rules: [2014-SR-13.16.2-6]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.16.2 SR6 (Data description entry). A refusal: the rule
      *> forbids line 5 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1549 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r10 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CR77.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       77  C CONSTANT RECORD PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "OK".
           STOP RUN.
