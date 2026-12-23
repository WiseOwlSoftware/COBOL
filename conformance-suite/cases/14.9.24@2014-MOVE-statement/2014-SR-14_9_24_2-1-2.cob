      *>--- conformance-case
      *> id: 2014-SR-14_9_24_2-1-2
      *> rules: [2014-SR-14.9.24.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.24.2 SR1 (MOVE statement). A refusal: the rule
      *> forbids line 8 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL0809 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r18 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MOBJECTRECEIV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE.
       01 X PIC X(8) VALUE "ABCDEFGH".
       PROCEDURE DIVISION.
           MOVE X TO O
           STOP RUN.
