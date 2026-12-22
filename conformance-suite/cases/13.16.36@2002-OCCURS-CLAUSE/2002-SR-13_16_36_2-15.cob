      *>--- conformance-case
      *> id: 2002-SR-13_16_36_2-15
      *> rules: [2002-SR-13.16.36.2-15, 2014-SR-13.18.38.2-16]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.36.2 SR15 (OCCURS clause). A refusal: the rule
      *> forbids line 7 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL0850 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCC15.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 3.
       01 T.
           05 E PIC X OCCURS 5 TO 3 DEPENDING ON N.
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
