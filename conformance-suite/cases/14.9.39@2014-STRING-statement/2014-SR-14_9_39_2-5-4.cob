      *>--- conformance-case
      *> id: 2014-SR-14_9_39_2-5-4
      *> rules: [2014-SR-14.9.39.2-5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.39.2 SR5 (STRING statement). A refusal: the rule
      *> forbids line 9 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1651 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r21 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S063NE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC N(5).
       01 E PIC NBN.
       PROCEDURE DIVISION.
       MAIN-P.
           STRING N"AB" DELIMITED BY SIZE INTO E.
           STOP RUN.
