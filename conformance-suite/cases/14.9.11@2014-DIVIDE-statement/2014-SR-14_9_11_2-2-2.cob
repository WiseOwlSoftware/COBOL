      *>--- conformance-case
      *> id: 2014-SR-14_9_11_2-2-2
      *> rules: [2014-SR-14.9.11.2-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.11.2 SR2 (DIVIDE statement). A refusal: the rule
      *> forbids line 10 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1675 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r17 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S51B2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(4) VALUE 7.
       01 Q PIC 9(4).
       01 X PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
           DIVIDE 2 INTO N GIVING Q REMAINDER X
           STOP RUN.
