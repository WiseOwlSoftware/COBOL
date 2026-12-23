      *>--- conformance-case
      *> id: 2014-SR-13_18_58_2-2
      *> rules: [2014-SR-13.18.58.2-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.58.2 SR2 (TYPEDEF clause). A refusal: the rule
      *> forbids line 6 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1530 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r14 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DTSR2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T TYPEDEF.
           05  A TYPE T.
       PROCEDURE DIVISION.
       MAIN-PARA.
           STOP RUN.
