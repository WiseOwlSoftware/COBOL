      *>--- conformance-case
      *> id: 2002-FMT-15_8_1
      *> rules: [2002-FMT-15.8.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.8.1 (ANNUITY function). A refusal: the rule forbids
      *> line 7 of the program below, and WiseOwl refuses it at 2002
      *> with COBOL1504 there; a compiler that accepts it fails. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ANNTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-R PIC 9.99.
       PROCEDURE DIVISION.
           MOVE FUNCTION ANNUITY (0) TO WS-R
           DISPLAY WS-R
           STOP RUN.
