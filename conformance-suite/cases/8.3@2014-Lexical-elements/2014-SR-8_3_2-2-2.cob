      *>--- conformance-case
      *> id: 2014-SR-8_3_2-2-2
      *> rules: [2014-SR-8.3.2-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.3.2 SR2 (Lexical elements). A refusal: the rule forbids
      *> line 8 of the program below, and WiseOwl refuses it at 2014
      *> with COBOL2631 there; a compiler that accepts it fails. Placed
      *> from written and run by inventory-2014 r6 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SEMINS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(3).
       01 M PIC 9(3).
       PROCEDURE DIVISION.
           MOVE 1 TO N;M.
           DISPLAY N M.
           STOP RUN.
