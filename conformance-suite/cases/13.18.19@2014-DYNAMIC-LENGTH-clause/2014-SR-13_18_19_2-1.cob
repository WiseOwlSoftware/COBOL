      *>--- conformance-case
      *> id: 2014-SR-13_18_19_2-1
      *> rules: [2014-SR-13.18.19.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.19.2 SR1 (DYNAMIC LENGTH clause). A refusal: the
      *> rule forbids line 5 of the program below, and WiseOwl refuses
      *> it at 2014 with COBOL1561 there; a compiler that accepts it
      *> fails. Placed from written and run by inventory-2014 r11 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  D DYNAMIC LENGTH VALUE "A".
       PROCEDURE DIVISION.
       P1.
           DISPLAY "OK"
           STOP RUN.
