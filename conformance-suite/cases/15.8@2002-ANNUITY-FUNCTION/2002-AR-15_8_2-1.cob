      *>--- conformance-case
      *> id: 2002-AR-15_8_2-1
      *> rules: [2002-AR-15.8.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.8.2 AR1 (ANNUITY function). A refusal: the rule
      *> forbids line 9 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL1627 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ANNTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 RATE-X PIC X(4) VALUE "0.05".
       01 RATE-N PIC 9V99 VALUE 0.05.
       01 RESULT PIC 9V9(6).
       PROCEDURE DIVISION.
           COMPUTE RESULT = FUNCTION ANNUITY(RATE-X, 2).
           DISPLAY RESULT.
           STOP RUN.
