      *>--- conformance-case
      *> id: 2002-SR-8_3_1_2_2_2-4-2
      *> rules: [2002-SR-8.3.1.2.2.2-4, 2014-SR-8.3.1.2.2.2-4,
      *>    SR-8.3.3.3.3-4]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2002-SR-8_3_1_2_2_2-4-2-control
      *>---
      *> §2002:8.3.1.2.2.2 SR4 (Numeric literals). A refusal: the rule
      *> forbids line 9 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL1661 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2002 w2 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2002:8.3.1.2.2.2 SR4: all significand digits zero, so the exponent digits shall all be zero. Line 15: 0.0E5.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DRAFT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC S9(5)V99.
       01 XE PIC -(5)9.99.
       PROCEDURE DIVISION.
<<         MOVE 0.0E5 TO X
           MOVE X TO XE
           DISPLAY XE
           STOP RUN.
