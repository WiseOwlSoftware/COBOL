      *>--- conformance-case
      *> id: 2014-AR-15_85_2-3
      *> rules: [2014-AR-15.85.2-3, 2014-RV-15.6-T22.79,
      *>    2014-AR-15.85.2-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.85.2 AR3 (TEST-FORMATTED-DATETIME function). A
      *> refusal: the rule forbids line 10 of the program below, and
      *> WiseOwl refuses it at 2014 with COBOL1627 there; a compiler
      *> that accepts it fails. Placed from written and run by
      *> inventory-2014 repair-r1 by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TFDMIX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(8) VALUE "20240101".
       01 N PIC N(8) VALUE N"20240101".
       01 R PIC 9(3).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME("YYYYMMDD" N)
           DISPLAY R
           STOP RUN.
