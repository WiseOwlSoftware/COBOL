      *>--- conformance-case
      *> id: 2002-SR-14_8_36_2-15
      *> rules: [2002-SR-14.8.36.2-15]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.36.2 SR15 (SORT statement). A refusal: the rule
      *> forbids line 10 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL1757 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRTK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
           05 E OCCURS 3 TIMES.
               10 K PIC 9.
       PROCEDURE DIVISION.
           MOVE "312" TO T.
           SORT E.
           DISPLAY T.
           STOP RUN.
