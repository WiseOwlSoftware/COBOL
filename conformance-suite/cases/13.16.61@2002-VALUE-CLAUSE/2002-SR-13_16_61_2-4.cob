      *>--- conformance-case
      *> id: 2002-SR-13_16_61_2-4
      *> rules: [2002-SR-13.16.61.2-4, 2014-SR-13.18.63.2-4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.61.2 SR4 (VALUE clause). A refusal: the rule
      *> forbids line 5 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL1740 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-ITEM PIC X(3) VALUE "ABCD".
       PROCEDURE DIVISION.
           DISPLAY WS-ITEM.
           STOP RUN.
