      *>--- conformance-case
      *> id: 2014-SR-8_3_2-7
      *> rules: [2014-SR-8.3.2-7]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.3.2 SR7 (Lexical elements). A refusal: the rule forbids
      *> line 7 of the program below, and WiseOwl refuses it at 2014
      *> with COBOL2096 there; a compiler that accepts it fails. Placed
      *> from written and run by inventory-2014 r6 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NOCOLON.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(5) VALUE "abcde".
       PROCEDURE DIVISION.
           DISPLAY A(2 3).
           STOP RUN.
