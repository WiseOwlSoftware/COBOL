      *>--- conformance-case
      *> id: 2002-AR-15_2-p2
      *> rules: [2002-AR-15.2-p2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.2 p2 (Intrinsic functions). A refusal: the rule
      *> forbids line 7 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL1627 there; a compiler that accepts it fails.
      *> Placed from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 9V9.
       PROCEDURE DIVISION.
           COMPUTE R = FUNCTION SQRT("ABC").
           DISPLAY R.
           STOP RUN.
