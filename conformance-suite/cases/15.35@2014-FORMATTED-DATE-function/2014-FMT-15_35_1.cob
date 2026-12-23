      *>--- conformance-case
      *> id: 2014-FMT-15_35_1
      *> rules: [2014-FMT-15.35.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.35.1 (FORMATTED-DATE function). A refusal: the rule
      *> forbids line 11 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1504 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RF103.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G PIC X(3) VALUE "abc".
       01 N PIC 9(5).
       01 X PIC X(8).
       01 D PIC 9(8) VALUE 154000.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION FORMATTED-DATE("YYYYMMDD" D 1) TO X
           DISPLAY X
           STOP RUN.
