      *>--- conformance-case
      *> id: 2014-SR-13_18_45_2-5-2
      *> rules: [2014-SR-13.18.45.2-5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.45.2 SR5 (RENAMES clause). A refusal: the rule
      *> forbids line 9 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1655 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r13 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R588.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
          05 A PIC X(2).
             88 AON VALUE "ON".
          05 B PIC X(2).
       66 R1 RENAMES AON.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "RAN".
           STOP RUN.
