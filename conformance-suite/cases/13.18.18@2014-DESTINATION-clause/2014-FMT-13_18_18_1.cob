      *>--- conformance-case
      *> id: 2014-FMT-13_18_18_1
      *> rules: [2014-FMT-13.18.18.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.18.1 (DESTINATION clause). A refusal: the rule
      *> forbids line 7 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL0001 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r36 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> 2014-FMT-13.18.18.1: DESTINATION needs at least one
      *> identifier.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X DESTINATION IS.
       01 B PIC X.
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
