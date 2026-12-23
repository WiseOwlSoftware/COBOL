      *>--- conformance-case
      *> id: 2014-AR-15_23_2-2
      *> rules: [2014-AR-15.23.2-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.23.2 AR2 (DISPLAY-OF function). A refusal: the rule
      *> forbids line 11 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1546 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r43 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DSPNAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NN PIC N(3) VALUE N"ABC".
       01 AQ PIC X VALUE "?".
       01 NQ PIC N VALUE N"?".
       01 R PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION DISPLAY-OF (NN, NQ) TO R
           DISPLAY R
           STOP RUN.
