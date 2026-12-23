      *>--- conformance-case
      *> id: 2014-SR-14_9_21_2-4-3
      *> rules: [2014-SR-14.9.21.2-4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.21.2 SR4 (INSPECT statement). A refusal: the rule
      *> forbids line 9 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL2306 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r18 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C-NATDELIM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S PIC X(4).
       01 CT PIC 9(3) VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INSPECT S TALLYING CT FOR CHARACTERS BEFORE N"A"
           STOP RUN.
