      *>--- conformance-case
      *> id: 2014-FMT-13_18_63_1
      *> rules: [2014-FMT-13.18.63.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.63.1 (VALUE clause). A refusal: the rule forbids
      *> line 7 of the program below, and WiseOwl refuses it at 2014
      *> with COBOL1585 there; a compiler that accepts it fails. Placed
      *> from written and run by inventory-2014 r38 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(3).
       01 N PIC 9.
       01 B PIC X VALUE "A" "B".
       PROCEDURE DIVISION.
       M.
           DISPLAY B.
           STOP RUN.
