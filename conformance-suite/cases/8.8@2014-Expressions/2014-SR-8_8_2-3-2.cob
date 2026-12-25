      *>--- conformance-case
      *> id: 2014-SR-8_8_2-3-2
      *> rules: [2014-SR-8.8.2-3, 2002-SR-8.8.2-3, SR-8.8.2-3]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-8_8_2-3-2-control
      *>---
      *> §2014:8.8.2 SR3 (Expressions). A refusal: the rule forbids line
      *> 10 of the program below, and WiseOwl refuses it at 2014 with
      *> COBOL2995 there; a compiler that accepts it fails. Placed from
      *> written and run by inventory-2014 r7 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BS4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B1 PIC 1(4) VALUE B"1100".
       01 B2 PIC 1(4) VALUE B"1010".
       01 BR PIC 1(4).
       01 N1 PIC 9(4) VALUE 1010.
       PROCEDURE DIVISION.
<<         COMPUTE BR = B1) B-AND (B2
           DISPLAY "DONE"
           STOP RUN.
