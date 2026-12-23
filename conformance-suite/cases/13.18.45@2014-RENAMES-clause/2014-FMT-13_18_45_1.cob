      *>--- conformance-case
      *> id: 2014-FMT-13_18_45_1
      *> rules: [2014-FMT-13.18.45.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.45.1 (RENAMES clause). A refusal: the rule forbids
      *> line 10 of the program below, and WiseOwl refuses it at 2014
      *> with COBOL0001 there; a compiler that accepts it fails. Placed
      *> from written and run by inventory-2014 r36 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> 2014-FMT-13.18.45.1: the second data-name needs THROUGH or
      *> THRU.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
         05 A PIC X.
         05 B PIC X.
       66 C RENAMES A B.
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
