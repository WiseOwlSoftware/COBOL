      *>--- conformance-case
      *> id: 2014-SR-14_9_24_2-12
      *> rules: [2014-SR-14.9.24.2-12]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.24.2 SR12 (MOVE statement). A refusal: the rule
      *> forbids line 11 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1757 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r18 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DRAFT056.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 A PIC X(3) VALUE "ABC".
       01 H.
          05 A PIC X(3).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE CORRESPONDING G TO H(1:3).
           STOP RUN.
