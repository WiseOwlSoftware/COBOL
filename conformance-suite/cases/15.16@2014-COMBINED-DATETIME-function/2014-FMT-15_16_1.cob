      *>--- conformance-case
      *> id: 2014-FMT-15_16_1
      *> rules: [2014-FMT-15.16.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.16.1 (COMBINED-DATETIME function). A refusal: the rule
      *> forbids line 11 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1504 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RF102.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G PIC X(3) VALUE "abc".
       01 N PIC 9(5).
       01 X PIC X(5).
       01 D PIC 9(8) VALUE 154000.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION COMBINED-DATETIME(D 1 2) TO N
           DISPLAY N(1:5)
           STOP RUN.
