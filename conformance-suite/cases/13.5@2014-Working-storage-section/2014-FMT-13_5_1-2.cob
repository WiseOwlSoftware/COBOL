      *>--- conformance-case
      *> id: 2014-FMT-13_5_1-2
      *> rules: [2014-FMT-13.5.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.5.1 (Working-storage section). A refusal: the rule
      *> forbids line 5 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL0001 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RF052.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       RD RP9.
       01 X9 PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "X"
           STOP RUN.
