      *>--- conformance-case
      *> id: 2014-FMT-13_18_31_1
      *> rules: [2014-FMT-13.18.31.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.31.1 (INVALID clause). A refusal: the rule forbids
      *> line 6 of the program below, and WiseOwl refuses it at 2014
      *> with COBOL5506 there; a compiler that accepts it fails. Placed
      *> from written and run by inventory-2014 r36 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> 2014-FMT-13.18.31.1: WHEN is a required word.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 INVALID A > 1.
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
