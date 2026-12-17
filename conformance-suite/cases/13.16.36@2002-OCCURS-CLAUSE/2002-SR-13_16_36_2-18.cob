      *>--- conformance-case
      *> id: 2002-SR-13_16_36_2-18
      *> rules: [2002-SR-13.16.36.2-18]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.36.2 SR18 (OCCURS clause). A refusal: the rule
      *> forbids line 8 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL2270 there; a compiler that accepts it fails.
      *> Placed from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ODOTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CTL.
           05 CNT PIC 9 VALUE 3.
       01 REC.
           05 TBL OCCURS 1 TO 5 DEPENDING ON CNT OF TBL.
               10 CNT PIC 9.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
