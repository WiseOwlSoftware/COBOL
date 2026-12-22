      *>--- conformance-case
      *> id: 2014-SR-14_9_11_2-3-2
      *> rules: [2014-SR-14.9.11.2-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.11.2 SR3 (DIVIDE statement). A refusal: the rule
      *> forbids line 9 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL0844 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r17 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S51C2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(4) VALUE 40.
       01 R PIC 9(4).
       PROCEDURE DIVISION.
       MAIN.
           DIVIDE N INTO "40" GIVING R
           STOP RUN.
