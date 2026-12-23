      *>--- conformance-case
      *> id: 2014-GR-13_18_20_3-1-2
      *> rules: [2014-GR-13.18.20.3-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.20.3 GR1 (Entry-name clause). A refusal: the rule
      *> forbids line 9 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL5506 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r11 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  FILLER.
           05  A PIC X VALUE "Q".
       PROCEDURE DIVISION.
       P1.
           DISPLAY A OF FILLER
           STOP RUN.
