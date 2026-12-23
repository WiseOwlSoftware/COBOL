      *>--- conformance-case
      *> id: 2014-FMT-13_18_10_1
      *> rules: [2014-FMT-13.18.10.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.10.1 (BLOCK CONTAINS clause). A refusal: the rule
      *> forbids line 13 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL5506 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r37 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AL IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "f.dat".
       
       DATA DIVISION.
       FILE SECTION.
       FD F BLOCK CONTAINS RECORDS.
       01 R PIC X(4).
       
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
