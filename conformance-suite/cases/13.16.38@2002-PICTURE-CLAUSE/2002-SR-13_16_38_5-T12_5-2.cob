      *>--- conformance-case
      *> id: 2002-SR-13_16_38_5-T12_5-2
      *> rules: [2002-SR-13.16.38.5-T12.5, 2014-SR-13.18.40.5-T12.5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.38.5 Table 12 row 5 (PICTURE clause). A refusal:
      *> the rule forbids line 9 of the program below, and WiseOwl
      *> refuses it at 2002 with COBOL1673 there; a compiler that
      *> accepts it fails. Placed from written and run by inventory-2002
      *> w3 by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T12R.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE US IS "en-US".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R   PIC 9Z9 LOCALE IS US SIZE IS 6.
       PROCEDURE DIVISION.
           MOVE 5 TO R
           DISPLAY "[" R "]"
           STOP RUN.
