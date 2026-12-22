      *>--- conformance-case
      *> id: 2014-SR-12_3_7_2-13-2
      *> rules: [2014-SR-12.3.7.2-13]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:12.3.7.2 SR13 (REPOSITORY paragraph). A refusal: the rule
      *> forbids line 9 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1649 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r9 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S021A131.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION ALL INTRINSIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TEST-FORMATTED-DATETIME PIC X.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
