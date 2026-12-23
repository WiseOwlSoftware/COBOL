      *>--- conformance-case
      *> id: 2014-SR-14_9_25_2-1-2
      *> rules: [2014-SR-14.9.25.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.25.2 SR1 (MULTIPLY statement). A refusal: the rule
      *> forbids line 9 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL0844 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r18 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DRAFT056.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(2) VALUE "12".
       01 R PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MULTIPLY 2 BY A GIVING R.
           STOP RUN.
