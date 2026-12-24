      *>--- conformance-case
      *> id: 2014-SR-12_4_4_7_2-1
      *> rules: [2014-SR-12.4.4.7.2-1, 2014-FMT-12.4.4.7.1,
      *>    2014-SR-12.4.4.12.2-1]
      *> flag: {kind: syntax, at: [2014]}
      *> control: 2014-SR-12_4_4_7_2-1-control
      *> source-format: fixed
      *>---
      *> §2014:12.4.4.7.2 SR1 (FILE STATUS clause). A refusal: the rule
      *> forbids line 7 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL2024 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 repair-r1 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FSSUB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "f.dat"
<<             FILE STATUS IS ST (1).
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R PIC X.
       WORKING-STORAGE SECTION.
       01 T.
          05 ST PIC XX OCCURS 3.
       PROCEDURE DIVISION.
           STOP RUN.
