      *>--- conformance-case
      *> id: 2002-AR-15_59_2-1
      *> rules: [2002-AR-15.59.2-1, 2014-AR-15.67.2-1, AR-15.72.3-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.59.2 AR1 (ORD-MIN function). A refusal: the rule
      *> forbids line 9 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL1627 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ORDMINT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B1 PIC 1(4) VALUE B"1010".
       01 A1 PIC X(4) VALUE "1010".
       01 N1 PIC 9(4).
       PROCEDURE DIVISION.
           COMPUTE N1 = FUNCTION ORD-MIN(B1)
           DISPLAY N1
           STOP RUN.
