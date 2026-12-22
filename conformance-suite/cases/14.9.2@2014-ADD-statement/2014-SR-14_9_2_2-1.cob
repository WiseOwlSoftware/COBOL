      *>--- conformance-case
      *> id: 2014-SR-14_9_2_2-1
      *> rules: [2014-SR-14.9.2.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.2.2 SR1 (ADD statement). A refusal: the rule forbids
      *> line 11 of the program below, and WiseOwl refuses it at 2014
      *> with COBOL0805 there; a compiler that accepts it fails. Placed
      *> from written and run by inventory-2014 r16 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ADDS1A.
      *> Refused (COBOL0805): format 1, composite of 32 digits.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(20) VALUE 1.
       01 B PIC V9(12) VALUE .5.
       01 R PIC 9(20)V9(11).
       PROCEDURE DIVISION.
       MAIN-P.
           ADD A TO B.
           STOP RUN.
