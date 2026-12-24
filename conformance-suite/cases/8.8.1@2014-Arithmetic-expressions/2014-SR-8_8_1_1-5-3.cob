      *>--- conformance-case
      *> id: 2014-SR-8_8_1_1-5-3
      *> rules: [2014-SR-8.8.1.1-5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.8.1.1 SR5 (Arithmetic expressions). A refusal: the rule
      *> forbids line 10 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL2995 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r7 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T5RV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 2.
       01 B PIC 9 VALUE 3.
       01 R PIC S9(4).
       PROCEDURE DIVISION.
       P1.
           COMPUTE R = A ) + ( B.
           DISPLAY R
           STOP RUN.
