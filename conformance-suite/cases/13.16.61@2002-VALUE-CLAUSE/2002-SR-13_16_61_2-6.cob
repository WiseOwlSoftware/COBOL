      *>--- conformance-case
      *> id: 2002-SR-13_16_61_2-6
      *> rules: [2002-SR-13.16.61.2-6, 2014-SR-13.18.63.2-6]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.61.2 SR6 (VALUE clause). A refusal: the rule
      *> forbids line 5 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL5982 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOLV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B-ITEM PIC 1(4) VALUE B"10101".
       PROCEDURE DIVISION.
           DISPLAY B-ITEM.
           STOP RUN.
