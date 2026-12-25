      *>--- conformance-case
      *> id: 2014-SR-8_3_1_2_2_2-2
      *> rules: [2014-SR-8.3.1.2.2.2-2, SR-8.3.3.3.3-2]
      *> requires: [A.3-1]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: 2014-SR-8_3_1_2_2_2-2-control
      *>---
      *> §2014:8.3.1.2.2.2 SR2 (Numeric literals). A refusal: the rule
      *> forbids line 8 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1661 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r5 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S6F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC S9(5)V99.
       01 XE PIC -(5)9.99.
       PROCEDURE DIVISION.
<<         MOVE 1.222222222222222222222222222222222222E0 TO X
           MOVE X TO XE
           DISPLAY XE
           STOP RUN.
