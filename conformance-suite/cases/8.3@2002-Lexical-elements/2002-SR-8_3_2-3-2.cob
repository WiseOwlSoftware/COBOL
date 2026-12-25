      *>--- conformance-case
      *> id: 2002-SR-8_3_2-3-2
      *> rules: [2002-SR-8.3.2-3, 2014-SR-8.3.2-3, SR-8.3.5-3,
      *>    1985-SR-IV.4.2.1-3]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: 2002-SR-8_3_2-3-2-control
      *>---
      *> §2002:8.3.2 SR3 (Lexical elements). A refusal: the rule forbids
      *> line 7 of the program below, and WiseOwl refuses it at 2002
      *> with COBOL5506 there; a compiler that accepts it fails. Placed
      *> from written and run by inventory-2002 w2 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N1 PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         MOVE 1 TO. N1
           DISPLAY "OK".
           STOP RUN.
