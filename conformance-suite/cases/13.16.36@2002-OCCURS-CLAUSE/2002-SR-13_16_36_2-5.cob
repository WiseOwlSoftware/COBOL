      *>--- conformance-case
      *> id: 2002-SR-13_16_36_2-5
      *> rules: [2002-SR-13.16.36.2-5, 2014-SR-13.18.38.2-5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.36.2 SR5 (OCCURS clause). A refusal: the rule
      *> forbids line 7 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL2024 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCCKEY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL.
          05 ENT OCCURS 3 TIMES
                 ASCENDING KEY IS K-VAL (1)
                 INDEXED BY IX.
             10 K-VAL PIC 9.
       PROCEDURE DIVISION.
           MOVE 1 TO K-VAL (1)
           DISPLAY K-VAL (1)
           STOP RUN.
