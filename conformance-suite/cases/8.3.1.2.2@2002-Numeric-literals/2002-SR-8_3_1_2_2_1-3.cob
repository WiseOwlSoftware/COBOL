      *>--- conformance-case
      *> id: 2002-SR-8_3_1_2_2_1-3
      *> rules: [2002-SR-8.3.1.2.2.1-3, 2014-SR-8.3.1.2.2.1-3,
      *>    SR-8.3.3.3.2-3, 1985-SR-IV.4.2.2.2.2-3]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: 2002-SR-8_3_1_2_2_1-3-control
      *>---
      *> §2002:8.3.1.2.2.1 SR3 (Numeric literals). A refusal: the rule
      *> forbids line 9 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL5506 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2002 w2 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2002:8.3.1.2.2.1 SR3 "A literal shall not contain more than one decimal point." Line 15 writes 1.2.3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DRAFT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC S9(5)V99.
       01 XE PIC -(5)9.99.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         MOVE 1.2.3 TO X
           MOVE X TO XE
           DISPLAY XE
           STOP RUN.
