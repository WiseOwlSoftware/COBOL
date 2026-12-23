      *>--- conformance-case
      *> id: 2014-AR-15_20_2-4-2
      *> rules: [2014-AR-15.20.2-4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.20.2 AR4 (DATE-TO-YYYYMMDD function). A refusal: the
      *> rule forbids line 10 of the program below, and WiseOwl refuses
      *> it at 2014 with COBOL1627 there; a compiler that accepts it
      *> fails. Placed from written and run by inventory-2014 r22 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DTY4R.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 F PIC 9(4)V9 VALUE 2000.5.
       01 I PIC 9(4) VALUE 2000.
       01 R PIC 9(8).
       PROCEDURE DIVISION.
           COMPUTE R =
               FUNCTION DATE-TO-YYYYMMDD(100, 50, F)
           STOP RUN.
