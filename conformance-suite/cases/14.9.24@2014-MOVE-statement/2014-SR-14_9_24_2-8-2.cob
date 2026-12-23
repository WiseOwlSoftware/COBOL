      *>--- conformance-case
      *> id: 2014-SR-14_9_24_2-8-2
      *> rules: [2014-SR-14.9.24.2-8]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.24.2 SR8 (MOVE statement). A refusal: the rule
      *> forbids line 9 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL0819 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r18 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DRAFT056.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S USAGE BINARY-DOUBLE VALUE 5.
       01 X PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE S TO X.
           STOP RUN.
