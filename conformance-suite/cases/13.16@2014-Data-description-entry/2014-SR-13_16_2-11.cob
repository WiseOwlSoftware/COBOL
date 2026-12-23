      *>--- conformance-case
      *> id: 2014-SR-13_16_2-11
      *> rules: [2014-SR-13.16.2-11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.16.2 SR11 (Data description entry). A refusal: the
      *> rule forbids line 5 of the program below, and WiseOwl refuses
      *> it at 2014 with COBOL2403 there; a compiler that accepts it
      *> fails. Placed from written and run by inventory-2014 r10 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S11B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G BLANK WHEN ZERO.
           05  A PIC 9(2).
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "OK".
           STOP RUN.
