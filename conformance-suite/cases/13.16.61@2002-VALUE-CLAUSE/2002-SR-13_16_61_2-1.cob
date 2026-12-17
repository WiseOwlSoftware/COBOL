      *>--- conformance-case
      *> id: 2002-SR-13_16_61_2-1
      *> rules: [2002-SR-13.16.61.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.61.2 SR1 (VALUE clause). A refusal: the rule
      *> forbids line 8 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL1703 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T-REC TYPEDEF STRONG.
          05 F1 PIC X.
          05 F2 PIC X.
       01 W TYPE T-REC VALUE "AB".
       PROCEDURE DIVISION.
           STOP RUN.
