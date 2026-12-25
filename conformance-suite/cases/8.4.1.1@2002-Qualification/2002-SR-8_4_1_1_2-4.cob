      *>--- conformance-case
      *> id: 2002-SR-8_4_1_1_2-4
      *> rules: [2002-SR-8.4.1.1.2-4, 1985-SR-IV.4.3.8.1-L2.4,
      *>    2014-SR-8.4.1.1.2-4, SR-8.4.2.2.3-4]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: 2002-SR-8_4_1_1_2-4-control
      *>---
      *> §2002:8.4.1.1.2 SR4 (Qualification). A refusal: the rule
      *> forbids line 9 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL1639 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. QUALORD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GRP-A.
          05 GRP-B.
             10 FLD PIC X VALUE "X".
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         DISPLAY FLD OF GRP-A OF GRP-B.
           STOP RUN.
