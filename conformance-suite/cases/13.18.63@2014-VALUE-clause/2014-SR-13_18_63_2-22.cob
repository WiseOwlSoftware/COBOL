      *>--- conformance-case
      *> id: 2014-SR-13_18_63_2-22
      *> rules: [2014-SR-13.18.63.2-22]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.63.2 SR22 (VALUE clause). A refusal: the rule
      *> forbids line 6 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL2048 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r18a by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D4322A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9.
          88 C VALUE 1 2 WHEN SET TO FALSE 2.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
