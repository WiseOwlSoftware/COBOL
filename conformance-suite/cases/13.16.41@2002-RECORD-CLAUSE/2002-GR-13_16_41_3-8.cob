      *>--- conformance-case
      *> id: 2002-GR-13_16_41_3-8
      *> rules: [2002-GR-13.16.41.3-8, 2014-GR-13.18.43.3-8]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.41.3 GR8 (RECORD clause). A refusal: the rule
      *> forbids line 10 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL2010 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RECSZ.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "RECSZ.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  F
           RECORD IS VARYING IN SIZE FROM 6 TO 20 CHARACTERS.
       01  R.
           05  R-N    PIC 9(5).
           05  R-T    PIC X OCCURS 1 TO 20 TIMES DEPENDING ON R-N.
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
