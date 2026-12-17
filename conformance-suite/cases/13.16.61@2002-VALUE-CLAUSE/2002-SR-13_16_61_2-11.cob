      *>--- conformance-case
      *> id: 2002-SR-13_16_61_2-11
      *> rules: [2002-SR-13.16.61.2-11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.61.2 SR11 (VALUE clause). A refusal: the rule
      *> forbids line 6 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL1702 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G VALUE "AB".
          05 X PIC X VALUE "A".
          05 Y PIC X.
       PROCEDURE DIVISION.
           DISPLAY G.
           STOP RUN.
