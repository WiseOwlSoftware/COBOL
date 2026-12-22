      *>--- conformance-case
      *> id: 2002-SR-13_16_61_2-18
      *> rules: [2002-SR-13.16.61.2-18, 2014-SR-13.18.63.2-21]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.61.2 SR18 (VALUE clause). A refusal: the rule
      *> forbids line 6 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL2961 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALTHRU.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-NUM PIC 99 VALUE 7.
           88  IN-RANGE VALUE 10 THROUGH 5.
       PROCEDURE DIVISION.
           IF IN-RANGE
               DISPLAY "IN"
           END-IF
           STOP RUN.
