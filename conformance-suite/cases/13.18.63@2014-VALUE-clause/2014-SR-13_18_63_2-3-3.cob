      *>--- conformance-case
      *> id: 2014-SR-13_18_63_2-3-3
      *> rules: [2014-SR-13.18.63.2-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.63.2 SR3 (VALUE clause). A refusal: the rule
      *> forbids line 6 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1625 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r14 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALFALSE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(3).
          88 LOW-N VALUE 1 WHEN SET TO FALSE IS -5.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "X"
           STOP RUN.
