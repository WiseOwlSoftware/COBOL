      *>--- conformance-case
      *> id: 2014-AR-15_93_2-4-2
      *> rules: [2014-AR-15.93.2-4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.93.2 AR4 (YEAR-TO-YYYY function). A refusal: the rule
      *> forbids line 11 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1627 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r25 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RY3F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B PIC 9(4)V9 VALUE 2000.0.
       01 C PIC 9(4) VALUE 2000.
       01 T PIC 9(4).
       01 E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE T = FUNCTION YEAR-TO-YYYY(5 50 B)
           STOP RUN.
