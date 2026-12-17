      *>--- conformance-case
      *> id: 2002-SR-13_16_36_2-1
      *> rules: [2002-SR-13.16.36.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.36.2 SR1 (OCCURS clause). A refusal: the rule
      *> forbids line 7 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL2404 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCCTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GRP.
          05 ITEM PIC X.
       01 TBL PIC X OCCURS 3 TIMES.
       PROCEDURE DIVISION.
           MOVE "A" TO TBL (1).
           DISPLAY TBL (1).
           STOP RUN.
