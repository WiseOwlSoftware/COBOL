      *>--- conformance-case
      *> id: 2014-GR-13_18_43_3-3
      *> rules: [2014-GR-13.18.43.3-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.43.3 GR3 (RECORD clause). A refusal: the rule
      *> forbids line 9 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL2010 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r13 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BITFIL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "bitfil.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F RECORD CONTAINS 2 CHARACTERS.
       01 R.
          05 B1 PIC 1 USAGE BIT.
          05 C1 PIC X.
          05 B2 PIC 1 USAGE BIT.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
