      *>--- conformance-case
      *> id: 2002-SR-13_16_36_2-7
      *> rules: [2002-SR-13.16.36.2-7]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.36.2 SR7 (OCCURS clause). A refusal: the rule
      *> forbids line 10 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL1637 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IDXTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL.
          05 ELEM PIC X OCCURS 3 TIMES INDEXED BY IX.
       01 N PIC 9.
       PROCEDURE DIVISION.
           SET IX TO 2
           MOVE IX TO N
           DISPLAY N
           STOP RUN.
