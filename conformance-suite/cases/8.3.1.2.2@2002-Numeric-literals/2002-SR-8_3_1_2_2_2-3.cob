      *>--- conformance-case
      *> id: 2002-SR-8_3_1_2_2_2-3
      *> rules: [2002-SR-8.3.1.2.2.2-3]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [2002]}
      *> control: 2002-SR-8_3_1_2_2_2-3-control
      *>---
      *> §2002:8.3.1.2.2.2 SR3 (Numeric literals). A refusal: the rule
      *> forbids line 7 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL1661 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXPTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9(3) VALUE 0.
       PROCEDURE DIVISION.
<<         COMPUTE X = 1.5E0002
           DISPLAY "OK"
           STOP RUN.
