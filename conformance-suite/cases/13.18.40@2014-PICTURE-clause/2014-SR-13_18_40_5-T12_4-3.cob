      *>--- conformance-case
      *> id: 2014-SR-13_18_40_5-T12_4-3
      *> rules: [2014-SR-13.18.40.5-T12.4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.40.5 Table 12 row 4 (PICTURE clause). A refusal:
      *> the rule forbids line 9 of the program below, and WiseOwl
      *> refuses it at 2014 with COBOL1673 there; a compiler that
      *> accepts it fails. Placed from written and run by inventory-2014
      *> r33 by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T12D.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE US IS "en-US".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R   PIC .+9 LOCALE IS US SIZE IS 6.
       PROCEDURE DIVISION.
           MOVE 5 TO R
           DISPLAY "[" R "]"
           STOP RUN.
