      *>--- conformance-case
      *> id: 2014-GR-8_5_1_9_2-p2
      *> rules: [2014-GR-8.5.1.9.2-p2, 2014-GR-8.5.1.9-2,
      *>    2014-SR-14.9.24.2-9]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.5.1.9.2 p2 (Variable-length groups). A refusal: the
      *> rule forbids line 15 of the program below, and WiseOwl refuses
      *> it at 2014 with COBOL1931 there; a compiler that accepts it
      *> fails. Placed from written and run by inventory-2014 repair-r1
      *> by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ELINC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A.
          05 TA OCCURS DYNAMIC CAPACITY IN CA FROM 1.
             10 A1 PIC X.
             10 A2 PIC X DYNAMIC LENGTH.
       01 B.
          05 TB OCCURS DYNAMIC CAPACITY IN CB FROM 1.
             10 B2 PIC X DYNAMIC LENGTH.
             10 B1 PIC X.
       PROCEDURE DIVISION.
       MAIN.
           MOVE A TO B
           STOP RUN.
