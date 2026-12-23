      *>--- conformance-case
      *> id: 2002-AR-15_58_2-1
      *> rules: [2002-AR-15.58.2-1, 2014-AR-15.66.2-1, AR-15.71.3-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.58.2 AR1 (ORD-MAX function). A refusal: the rule
      *> forbids line 11 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL1627 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ORDMAXB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N1 PIC 9 VALUE 1.
       01 N2 PIC 9 VALUE 2.
       01 B1 PIC 1 VALUE B"1".
       01 B2 PIC 1 VALUE B"0".
       01 R PIC 9 VALUE 0.
       PROCEDURE DIVISION.
           COMPUTE R = FUNCTION ORD-MAX(B1 B2)
           DISPLAY R
           STOP RUN.
