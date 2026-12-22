      *>--- conformance-case
      *> id: 2014-GR-13_18_60_3-17
      *> rules: [2014-GR-13.18.60.3-17, 2014-DOC-A.3-13,
      *>    2014-FMT-13.18.60.1, 2014-GR-8.5.2.10-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.60.3 GR17 (USAGE clause). A refusal: the rule
      *> forbids line 5 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1564 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 repair-r1 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P34.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D USAGE FLOAT-DECIMAL-34.
       PROCEDURE DIVISION.
           STOP RUN.
