      *>--- conformance-case
      *> id: 2002-GR-8_5_2_6-1-2
      *> rules: [2002-GR-8.5.2.6-1, 2014-GR-8.5.2.7-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.5.2.6 GR1 (Class and category of data items and
      *> literals). A refusal: the rule forbids line 11 of the program
      *> below, and WiseOwl refuses it at 2002 with COBOL0844 there; a
      *> compiler that accepts it fails. Placed from written and run by
      *> inventory-2002 w3 by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IDXNUM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL VALUE "ABCDE".
          05 ELT PIC X OCCURS 5 TIMES INDEXED BY IX.
       01 EXPL-IDX USAGE INDEX.
       01 N PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
           SET IX TO 3
           COMPUTE N = EXPL-IDX + 1
           DISPLAY N
           STOP RUN.
