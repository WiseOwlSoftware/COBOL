      *>--- conformance-case
      *> id: 2002-SR-13_16_61_2-12
      *> rules: [2002-SR-13.16.61.2-12]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.61.2 SR12 (VALUE clause). A refusal: the rule
      *> forbids line 6 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL1702 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1 VALUE "ABCD".
           05 F1 PIC X(4) JUSTIFIED RIGHT.
       PROCEDURE DIVISION.
           DISPLAY F1.
           STOP RUN.
