      *>--- conformance-case
      *> id: 2002-FMT-15_18_1
      *> rules: [2002-FMT-15.18.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.18.1 (DATE-TO-YYYYMMDD function). A refusal: the rule
      *> forbids line 7 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL1504 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 9(8).
       PROCEDURE DIVISION.
           COMPUTE R = FUNCTION DATE-TO-YYYYMMDD (850101 50 2000 7)
           DISPLAY R
           STOP RUN.
