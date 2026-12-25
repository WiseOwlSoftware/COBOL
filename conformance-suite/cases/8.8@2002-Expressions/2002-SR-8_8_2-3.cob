      *>--- conformance-case
      *> id: 2002-SR-8_8_2-3
      *> rules: [2002-SR-8.8.2-3, SR-8.8.2-3, 2014-SR-8.8.2-3]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2002-SR-8_8_2-3-control
      *>---
      *> §2002:8.8.2 SR3 (Expressions). A refusal: the rule forbids line
      *> 9 of the program below, and WiseOwl refuses it at 2002 with
      *> COBOL5506 there; a compiler that accepts it fails. Placed from
      *> written and run by inventory-2002 pilot by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BSR3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B1 PIC 1(4) VALUE B"1100".
       01 B2 PIC 1(4) VALUE B"1010".
       01 BR PIC 1(4) VALUE B"0000".
       PROCEDURE DIVISION.
<<         COMPUTE BR = (B1 B-AND B2.
           DISPLAY "DONE"
           STOP RUN.
