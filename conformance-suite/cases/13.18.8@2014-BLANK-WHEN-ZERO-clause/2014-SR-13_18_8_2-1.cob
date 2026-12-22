      *>--- conformance-case
      *> id: 2014-SR-13_18_8_2-1
      *> rules: [2014-SR-13.18.8.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.8.2 SR1 (BLANK WHEN ZERO clause). A refusal: the
      *> rule forbids line 5 of the program below, and WiseOwl refuses
      *> it at 2014 with COBOL2403 there; a compiler that accepts it
      *> fails. Placed from written and run by inventory-2014 r11 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G BLANK WHEN ZERO.
           05  X PIC 9(3).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "DONE".
           STOP RUN.
