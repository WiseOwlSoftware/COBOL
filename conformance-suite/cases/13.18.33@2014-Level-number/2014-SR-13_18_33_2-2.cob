      *>--- conformance-case
      *> id: 2014-SR-13_18_33_2-2
      *> rules: [2014-SR-13.18.33.2-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.33.2 SR2 (Level-number). A refusal: the rule
      *> forbids line 11 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1746 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r12 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L2SD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "l2sd.tmp".
       DATA DIVISION.
       FILE SECTION.
       SD  SW.
       01  S-REC PIC X(10).
       77  S-BAD PIC X(3).
       PROCEDURE DIVISION.
           STOP RUN.
