      *>--- conformance-case
      *> id: 2002-AR-15_12_2-1
      *> rules: [2002-AR-15.12.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.12.2 AR1 (BYTE-LENGTH function). A refusal: the rule
      *> forbids line 7 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL1627 there; a compiler that accepts it fails.
      *> Placed from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BYTELEN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9(3) VALUE 0.
       PROCEDURE DIVISION.
           COMPUTE WS-N = FUNCTION BYTE-LENGTH(123)
           DISPLAY WS-N
           STOP RUN.
