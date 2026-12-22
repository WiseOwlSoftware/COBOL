      *>--- conformance-case
      *> id: 2014-SR-13_18_63_2-13-2
      *> rules: [2014-SR-13.18.63.2-13]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.63.2 SR13 (VALUE clause). A refusal: the rule
      *> forbids line 6 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1702 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r14 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D4313B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G GROUP-USAGE NATIONAL VALUE N"AB".
          05 A PIC N(2) JUSTIFIED.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
