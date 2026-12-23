      *>--- conformance-case
      *> id: 2002-SR-8_8_2-2
      *> rules: [2002-SR-8.8.2-2, 2014-SR-8.8.2-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.8.2 SR2 (Expressions). A refusal: the rule forbids line
      *> 9 of the program below, and WiseOwl refuses it at 2002 with
      *> COBOL1511 there; a compiler that accepts it fails. Placed from
      *> the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOLEND.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B1 PIC 1(4) VALUE B"1100".
       01 B2 PIC 1(4).
       01 N1 PIC 9(4) VALUE 1010.
       PROCEDURE DIVISION.
           COMPUTE B2 = B1 B-AND N1
           DISPLAY B2
           STOP RUN.
