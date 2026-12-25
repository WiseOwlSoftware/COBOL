      *>--- conformance-case
      *> id: 2014-SR-8_3_1_2_2_1-2
      *> rules: [2014-SR-8.3.1.2.2.1-2, 2002-SR-8.3.1.2.2.1-2,
      *>    SR-8.3.3.3.2-2, 1985-SR-IV.4.2.2.2.2-2]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: 2014-SR-8_3_1_2_2_1-2-control
      *>---
      *> §2014:8.3.1.2.2.1 SR2 (Numeric literals). A refusal: the rule
      *> forbids line 7 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL5506 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r5 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S6T3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC S9(5)V99.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         MOVE 5+ TO X
           DISPLAY "OK"
           STOP RUN.
