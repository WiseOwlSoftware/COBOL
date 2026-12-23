      *>--- conformance-case
      *> id: 2014-FMT-14_9_35_1-5
      *> rules: [2014-FMT-14.9.35.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.35.1 (SET statement). A refusal: the rule forbids
      *> line 9 of the program below, and WiseOwl refuses it at 2014
      *> with COBOL2269 there; a compiler that accepts it fails. Placed
      *> from written and run by inventory-2014 r3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RF092.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S PIC S9(3).
       01 E PIC -999.
       PROCEDURE DIVISION.
       MAIN-P.
           SET CONTENT OF S TO FARTHEST-FROM-ZERO NEAREST-TO-ZERO
               SIGN NEGATIVE
           MOVE S TO E
           DISPLAY E
           STOP RUN.
