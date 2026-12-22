      *>--- conformance-case
      *> id: 2002-SR-12_2_5_2-3-2
      *> rules: [2002-SR-12.2.5.2-3, 2014-SR-12.3.5.2-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:12.2.5.2 SR3 (OBJECT-COMPUTER paragraph). A refusal: the
      *> rule forbids line 5 of the program below, and WiseOwl refuses
      *> it at 2002 with COBOL1664 there; a compiler that accepts it
      *> fails. Placed from written and run by inventory-2002 w1 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. CHARACTER CLASSIFICATION IS NOLOC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X VALUE "A".
       PROCEDURE DIVISION.
           DISPLAY X
           STOP RUN.
