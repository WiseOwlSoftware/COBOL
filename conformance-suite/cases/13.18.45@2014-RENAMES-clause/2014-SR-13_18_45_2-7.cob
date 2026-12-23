      *>--- conformance-case
      *> id: 2014-SR-13_18_45_2-7
      *> rules: [2014-SR-13.18.45.2-7]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.45.2 SR7 (RENAMES clause). A refusal: the rule
      *> forbids line 8 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL2024 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r13 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7D3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
          05 A PIC X(2).
          05 T PIC X(2) OCCURS 3.
       66 X1 RENAMES A THRU T(2).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "RAN".
           STOP RUN.
