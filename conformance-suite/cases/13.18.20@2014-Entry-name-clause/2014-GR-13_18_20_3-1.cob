      *>--- conformance-case
      *> id: 2014-GR-13_18_20_3-1
      *> rules: [2014-GR-13.18.20.3-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.20.3 GR1 (Entry-name clause). A refusal: the rule
      *> forbids line 7 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL5506 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r11 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  FILLER PIC X(4).
           05  B REDEFINES FILLER PIC 9(4).
       PROCEDURE DIVISION.
       P1.
           DISPLAY "OK"
           STOP RUN.
