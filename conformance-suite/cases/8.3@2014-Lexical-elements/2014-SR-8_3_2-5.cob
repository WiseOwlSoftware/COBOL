      *>--- conformance-case
      *> id: 2014-SR-8_3_2-5
      *> rules: [2014-SR-8.3.2-5, 2002-SR-8.3.2-5, 1985-SR-IV.4.2.1-5,
      *>    SR-8.3.5-5]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: 2014-SR-8_3_2-5-control
      *>---
      *> §2014:8.3.2 SR5 (Lexical elements). A refusal: the rule forbids
      *> line 7 of the program below, and WiseOwl refuses it at 2014
      *> with COBOL2633 there; a compiler that accepts it fails. Placed
      *> from written and run by inventory-2014 r6 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OPGLUE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(2).
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         MOVE"AB" TO A.
           DISPLAY A.
           STOP RUN.
