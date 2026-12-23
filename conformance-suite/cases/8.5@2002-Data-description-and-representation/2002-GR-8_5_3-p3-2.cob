      *>--- conformance-case
      *> id: 2002-GR-8_5_3-p3-2
      *> rules: [2002-GR-8.5.3-p3, 2014-GR-8.5.2-p2, 2014-GR-8.5.1.9-p4,
      *>    2014-SR-14.9.24.2-2, 2014-GR-8.5.3-p3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.5.3 p3 (Data description and representation). A
      *> refusal: the rule forbids line 13 of the program below, and
      *> WiseOwl refuses it at 2002 with COBOL1533 there; a compiler
      *> that accepts it fails. Placed from written and run by
      *> inventory-2002 w3 by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBSTRONG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC-T TYPEDEF STRONG.
          05 SUB.
             10 F1 PIC X(2).
             10 F2 PIC X(2).
       01 A TYPE REC-T.
       01 W PIC X(4).
       PROCEDURE DIVISION.
           MOVE "ABCD" TO W
           MOVE W TO SUB OF A
           DISPLAY F1 OF A
           STOP RUN.
