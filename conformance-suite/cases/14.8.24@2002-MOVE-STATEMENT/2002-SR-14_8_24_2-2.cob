      *>--- conformance-case
      *> id: 2002-SR-14_8_24_2-2
      *> rules: [2002-SR-14.8.24.2-2, 2014-SR-14.9.24.2-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.24.2 SR2 (MOVE statement). A refusal: the rule
      *> forbids line 10 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL1533 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MVSTRONG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T-REC TYPEDEF STRONG.
           05 T-A PIC X(3).
       01 R1 TYPE T-REC.
       01 R2 TYPE T-REC.
       PROCEDURE DIVISION.
           MOVE "ABC" TO R1.
           STOP RUN.
