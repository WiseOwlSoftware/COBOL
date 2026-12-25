      *>--- conformance-case
      *> id: 2014-SR-8_8_1_1-5
      *> rules: [2014-SR-8.8.1.1-5, 2002-SR-8.8.1.1-5,
      *>    1985-SR-VI.6.2.3-4]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85, 2002, 2014]}
      *> control: 2014-SR-8_8_1_1-5-control
      *>---
      *> §2014:8.8.1.1 SR5 (Arithmetic expressions). A refusal: the rule
      *> forbids line 10 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL0001 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r7 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T5BT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 2.
       01 B PIC 9 VALUE 3.
       01 R PIC S9(4).
       PROCEDURE DIVISION.
       P1.
<<         COMPUTE R = * A.
           DISPLAY "OK"
           STOP RUN.
