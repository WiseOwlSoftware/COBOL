      *>--- conformance-case
      *> id: 2002-SR-8_3_1_2_2_2-2
      *> rules: [2002-SR-8.3.1.2.2.2-2]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [2002]}
      *> control: 2002-SR-8_3_1_2_2_2-2-control
      *>---
      *> §2002:8.3.1.2.2.2 SR2 (Numeric literals). A refusal: the rule
      *> forbids line 7 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL1661 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FLTLIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9(4).
       PROCEDURE DIVISION.
<<         COMPUTE X = 1.2345678901234567890123456789012E2
           DISPLAY "OK"
           STOP RUN.
