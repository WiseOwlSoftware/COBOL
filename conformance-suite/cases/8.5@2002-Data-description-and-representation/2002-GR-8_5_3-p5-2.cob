      *>--- conformance-case
      *> id: 2002-GR-8_5_3-p5-2
      *> rules: [2002-GR-8.5.3-p5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.5.3 p5 (Data description and representation). A
      *> refusal: the rule forbids line 17 of the program below, and
      *> WiseOwl refuses it at 2002 with COBOL1533 there; a compiler
      *> that accepts it fails. Placed from written and run by
      *> inventory-2002 w3 by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPOS2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC-T TYPEDEF STRONG.
          05 G1.
             10 F1 PIC X(2).
          05 G2.
             10 F2 PIC X(2).
       01 A TYPE REC-T.
       01 B TYPE REC-T.
       PROCEDURE DIVISION.
           MOVE "XY" TO F1 OF A
           MOVE "ZW" TO F2 OF A
           MOVE "  " TO F1 OF B
           MOVE "  " TO F2 OF B
           MOVE G1 OF A TO G2 OF B
           DISPLAY F2 OF B
           STOP RUN.
