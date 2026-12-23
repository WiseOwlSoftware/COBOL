      *>--- conformance-case
      *> id: 2014-SR-13_18_64_2-2
      *> rules: [2014-SR-13.18.64.2-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.64.2 SR2 (VARYING clause). A refusal: the rule
      *> forbids line 7 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL9097 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r19 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S44V2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X         PIC 9.
       01  REC.
           05  ROW   OCCURS 2 VARYING X.
               10  S PIC 9.
       PROCEDURE DIVISION.
           VALIDATE REC
           STOP RUN.
