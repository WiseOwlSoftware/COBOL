      *>--- conformance-case
      *> id: 2014-FMT-13_2_1-3
      *> rules: [2014-FMT-13.2.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.2.1 (Data division structure). A refusal: the rule
      *> forbids line 10 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL0001 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RF039.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "rf1.dat".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W1 PIC X.
       FILE SECTION.
       FD F1.
       01 R1 PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "X"
           STOP RUN.
