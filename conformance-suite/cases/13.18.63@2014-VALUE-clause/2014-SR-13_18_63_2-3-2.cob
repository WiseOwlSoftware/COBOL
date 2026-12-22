      *>--- conformance-case
      *> id: 2014-SR-13_18_63_2-3-2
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
       PROGRAM-ID. VALTHRU.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(3).
          88 NEG VALUE 1 THRU +9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "X"
           STOP RUN.
