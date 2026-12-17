      *>--- conformance-case
      *> id: 2002-SR-8_8_2-5
      *> rules: [2002-SR-8.8.2-5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.8.2 SR5 (Expressions). A refusal: the rule forbids line
      *> 9 of the program below, and WiseOwl refuses it at 2002 with
      *> COBOL1719 there; a compiler that accepts it fails. Placed from
      *> the audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOLEXP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B1 PIC 1(4) VALUE B"1100".
       01 B2 PIC 1(4) VALUE B"1010".
       01 BR PIC 1(4).
       PROCEDURE DIVISION.
           COMPUTE BR = B1 B-AND B-NOT B-NOT B2.
           DISPLAY BR.
           STOP RUN.
