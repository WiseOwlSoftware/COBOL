      *>--- conformance-case
      *> id: 2002-FMT-15_80_1
      *> rules: [2002-FMT-15.80.1, 2014-RV-15.6-T22.86,
      *>    2014-FMT-15.92.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.80.1 (WHEN-COMPILED function). A refusal: the rule
      *> forbids line 7 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL1504 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WCTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-WC PIC X(21).
       PROCEDURE DIVISION.
           MOVE FUNCTION WHEN-COMPILED (1) TO WS-WC
           DISPLAY "DONE"
           STOP RUN.
