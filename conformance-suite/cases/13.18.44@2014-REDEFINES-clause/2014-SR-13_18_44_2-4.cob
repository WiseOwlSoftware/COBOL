      *>--- conformance-case
      *> id: 2014-SR-13_18_44_2-4
      *> rules: [2014-SR-13.18.44.2-4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.44.2 SR4 (REDEFINES clause). A refusal: the rule
      *> forbids line 9 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1654 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r13 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
          05 G1.
             10 Q PIC XX.
          05 G2 REDEFINES G1.
             10 QR REDEFINES Q PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
