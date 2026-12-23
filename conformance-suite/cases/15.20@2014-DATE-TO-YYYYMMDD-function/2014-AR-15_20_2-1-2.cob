      *>--- conformance-case
      *> id: 2014-AR-15_20_2-1-2
      *> rules: [2014-AR-15.20.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.20.2 AR1 (DATE-TO-YYYYMMDD function). A refusal: the
      *> rule forbids line 10 of the program below, and WiseOwl refuses
      *> it at 2014 with COBOL1627 there; a compiler that accepts it
      *> fails. Placed from written and run by inventory-2014 r22 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 F PIC 9(7)V9 VALUE 100.5.
       01 I PIC 9(7) VALUE 100.
       01 R PIC 9(8)V9(5).
       PROCEDURE DIVISION.
           COMPUTE R =
               FUNCTION DATE-TO-YYYYMMDD(F, 50, 2000)
           STOP RUN.
