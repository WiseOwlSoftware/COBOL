      *>--- conformance-case
      *> id: 2002-SR-8_3_1_2_4_2-1
      *> rules: [2002-SR-8.3.1.2.4.2-1, 2002-FMT-8.3.1.2.4.1]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [2002]}
      *> control: 2002-SR-8_3_1_2_4_2-1-control
      *>---
      *> §2002:8.3.1.2.4.2 SR1 (National literals). A refusal: the rule
      *> forbids line 4 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL0900 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATLIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC N(2).
       PROCEDURE DIVISION.
<<         MOVE N"" TO W.
           STOP RUN.
