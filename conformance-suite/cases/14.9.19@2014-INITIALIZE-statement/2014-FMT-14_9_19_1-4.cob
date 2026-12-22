      *>--- conformance-case
      *> id: 2014-FMT-14_9_19_1-4
      *> rules: [2014-FMT-14.9.19.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.19.1 (INITIALIZE statement). A refusal: the rule
      *> forbids line 11 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL2269 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RF087.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
           05 GN PIC 9 VALUE 1.
           05 GX PIC X VALUE "a".
       PROCEDURE DIVISION.
       MAIN-P.
           INITIALIZE G THEN TO DEFAULT
           REPLACING NUMERIC DATA BY 5
           DISPLAY G
           STOP RUN.
