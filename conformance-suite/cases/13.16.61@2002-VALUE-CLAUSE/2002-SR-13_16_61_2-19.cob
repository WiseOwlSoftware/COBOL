      *>--- conformance-case
      *> id: 2002-SR-13_16_61_2-19
      *> rules: [2002-SR-13.16.61.2-19, 2014-SR-13.18.63.2-22]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.61.2 SR19 (VALUE clause). A refusal: the rule
      *> forbids line 6 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL2048 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR19T.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9 VALUE 1.
          88 OK-X VALUE 1 THRU 5 WHEN SET TO FALSE 3.
       PROCEDURE DIVISION.
           SET OK-X TO FALSE.
           DISPLAY X.
           STOP RUN.
