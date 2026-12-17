      *>--- conformance-case
      *> id: 2002-FMT-13_16_8_1
      *> rules: [2002-FMT-13.16.8.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.8.1 (BLANK WHEN ZERO clause). A refusal: the rule
      *> forbids line 5 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL5506 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BWZTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NUM PIC 9(4) BLANK WHEN.
       PROCEDURE DIVISION.
           MOVE 0 TO WS-NUM
           DISPLAY "[" WS-NUM "]"
           STOP RUN.
