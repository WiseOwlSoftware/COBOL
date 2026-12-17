      *>--- conformance-case
      *> id: 2002-SR-13_16_61_2-14
      *> rules: [2002-SR-13.16.61.2-14]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.61.2 SR14 (VALUE clause). A refusal: the rule
      *> forbids line 6 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL1944 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALTST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T.
           05  X PIC 9 VALUE 5 FROM (1) TO (3).
       PROCEDURE DIVISION.
           DISPLAY T.
           STOP RUN.
