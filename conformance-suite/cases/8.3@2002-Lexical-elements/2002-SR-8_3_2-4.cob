      *>--- conformance-case
      *> id: 2002-SR-8_3_2-4
      *> rules: [2002-SR-8.3.2-4, 1985-SR-IV.4.2.1-4, 2002-SR-8.8.1.1-5]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85, 2002]}
      *> control: 2002-SR-8_3_2-4-control
      *>---
      *> §2002:8.3.2 SR4 (Lexical elements). A refusal: the rule forbids
      *> line 7 of the program below, and WiseOwl refuses it at 2002
      *> with COBOL5506 there; a compiler that accepts it fails. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PAREN1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 999 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         COMPUTE X = (1 + 2.
           DISPLAY "OK".
           STOP RUN.
