      *>--- conformance-case
      *> id: 2002-SR-13_16_61_2-15
      *> rules: [2002-SR-13.16.61.2-15]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.61.2 SR15 (VALUE clause). A refusal: the rule
      *> forbids line 6 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL5506 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALSUB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
           05 E PIC 9 OCCURS 3 TIMES VALUE 7 FROM (1.5) TO (3).
       PROCEDURE DIVISION.
           DISPLAY E (1) E (2) E (3).
           STOP RUN.
