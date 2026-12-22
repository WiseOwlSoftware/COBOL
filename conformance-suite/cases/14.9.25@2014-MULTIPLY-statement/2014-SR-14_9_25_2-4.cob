      *>--- conformance-case
      *> id: 2014-SR-14_9_25_2-4
      *> rules: [2014-SR-14.9.25.2-4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.25.2 SR4 (MULTIPLY statement). A refusal: the rule
      *> forbids line 9 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL0805 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r18 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DRAFT056.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC V9(12) VALUE .5.
       01 B PIC 9(20) VALUE 2.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MULTIPLY A BY B.
           STOP RUN.
