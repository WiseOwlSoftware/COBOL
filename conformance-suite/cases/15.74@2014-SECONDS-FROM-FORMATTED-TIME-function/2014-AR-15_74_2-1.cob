      *>--- conformance-case
      *> id: 2014-AR-15_74_2-1
      *> rules: [2014-AR-15.74.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.74.2 AR1 (SECONDS-FROM-FORMATTED-TIME function). A
      *> refusal: the rule forbids line 9 of the program below, and
      *> WiseOwl refuses it at 2014 with COBOL1517 there; a compiler
      *> that accepts it fails. Placed from written and run by
      *> inventory-2014 r4 by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. AR1SFFT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  FMT  PIC X(8) VALUE "hh:mm:ss".
       01  R    PIC 9(5).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R = FUNCTION SECONDS-FROM-FORMATTED-TIME(
               FMT "01:02:03").
           DISPLAY R.
           STOP RUN.
