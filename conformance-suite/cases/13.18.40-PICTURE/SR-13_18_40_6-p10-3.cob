      *>--- conformance-case
      *> id: SR-13_18_40_6-p10-3
      *> rules: [SR-13.18.40.6-p10]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.40.6 (PICTURE clause). A refusal: the rule forbids
      *> line 9 of the program below, and WiseOwl refuses it at 2023
      *> with COBOL1673 there; a compiler that accepts it fails. Placed
      *> from written and run by inventory-2023 new-07 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T11C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE FR IS "fr-FR".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B2 PIC 9$9 LOCALE IS FR SIZE IS 8.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
