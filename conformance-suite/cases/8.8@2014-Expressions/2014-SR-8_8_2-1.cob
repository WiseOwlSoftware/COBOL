      *>--- conformance-case
      *> id: 2014-SR-8_8_2-1
      *> rules: [2014-SR-8.8.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.8.2 SR1 (Expressions). A refusal: the rule forbids line
      *> 10 of the program below, and WiseOwl refuses it at 2014 with
      *> COBOL1511 there; a compiler that accepts it fails. Placed from
      *> written and run by inventory-2014 r7 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BS1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B1 PIC 1(4) VALUE B"1100".
       01 B2 PIC 1(4) VALUE B"1010".
       01 BR PIC 1(4).
       01 N1 PIC 9(4) VALUE 1010.
       PROCEDURE DIVISION.
           COMPUTE BR = N1 B-AND B1
           DISPLAY BR
           STOP RUN.
