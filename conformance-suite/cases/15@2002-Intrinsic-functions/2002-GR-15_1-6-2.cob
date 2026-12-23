      *>--- conformance-case
      *> id: 2002-GR-15_1-6-2
      *> rules: [2002-GR-15.1-6, 2014-GR-15.2-6]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.1 GR6 (Intrinsic functions). A refusal: the rule
      *> forbids line 19 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL0844 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2002 w2 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> An index function is of class index, not numeric (15.1 GR6),
      *> so it is not an operand of an arithmetic expression
      *> (8.8.1: identifier referencing a numeric data item). Control:
      *> 2002-GR-15_1-6 (SET IX TO FUNCTION MAX(W1 W2)) is accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IDXFN2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL VALUE "ABCDE".
          05 ELT PIC X OCCURS 5 TIMES INDEXED BY IX.
       01 W1 USAGE INDEX.
       01 W2 USAGE INDEX.
       01 N PIC 99.
       PROCEDURE DIVISION.
           SET IX TO 2
           SET W1 TO IX
           SET IX TO 4
           SET W2 TO IX
           COMPUTE N = FUNCTION MAX(W1 W2) + 1
           DISPLAY N
           STOP RUN.
