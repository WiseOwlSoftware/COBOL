      *>--- conformance-case
      *> id: 2002-SR-13_16_36_2-17
      *> rules: [2002-SR-13.16.36.2-17]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.36.2 SR17 (OCCURS clause). A refusal: the rule
      *> forbids line 8 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL2788 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCCG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT PIC 9 VALUE 3.
       01 CNT2 PIC 9 VALUE 3 GLOBAL.
       01 GRP GLOBAL.
          05 ELT PIC X OCCURS 1 TO 5 DEPENDING ON CNT.
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
