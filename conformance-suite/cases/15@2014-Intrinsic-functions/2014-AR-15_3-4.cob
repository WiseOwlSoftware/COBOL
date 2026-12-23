      *>--- conformance-case
      *> id: 2014-AR-15_3-4
      *> rules: [2014-AR-15.3-4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.3 AR4 (Intrinsic functions). A refusal: the rule
      *> forbids line 15 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1637 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r22 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IDXNAME.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E PIC X OCCURS 5 INDEXED BY XI.
       01 IX1 USAGE INDEX.
       01 IX2 USAGE INDEX.
       01 N PIC 9.
       PROCEDURE DIVISION.
       MAIN.
           SET XI TO 2.
           SET IX1 TO XI.
           SET IX2 TO XI.
           MOVE FUNCTION ORD-MAX(XI IX1) TO N.
           DISPLAY N.
           STOP RUN.
