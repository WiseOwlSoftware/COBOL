      *>--- conformance-case
      *> id: 2014-FMT-13_4_5_1
      *> rules: [2014-FMT-13.4.5.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.4.5.1 (Sort-merge file description entry). A refusal:
      *> the rule forbids line 10 of the program below, and WiseOwl
      *> refuses it at 2014 with COBOL2423 there; a compiler that
      *> accepts it fails. Placed from written and run by inventory-2014
      *> r3 by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RF050.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S1 ASSIGN TO "rfs1".
       DATA DIVISION.
       FILE SECTION.
       SD S1 RECORD CONTAINS 4 CHARACTERS
           RECORD CONTAINS 4 CHARACTERS.
       01 SR1 PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "X"
           STOP RUN.
