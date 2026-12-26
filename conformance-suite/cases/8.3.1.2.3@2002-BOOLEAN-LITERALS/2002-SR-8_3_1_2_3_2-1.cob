      *>--- conformance-case
      *> id: 2002-SR-8_3_1_2_3_2-1
      *> rules: [2002-SR-8.3.1.2.3.2-1, 2002-FMT-8.3.1.2.3.1]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [2002]}
      *> control: 2002-SR-8_3_1_2_3_2-1-control
      *>---
      *> §2002:8.3.1.2.3.2 SR1 (Boolean literals). A refusal: the rule
      *> forbids line 5 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL0900 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOLLIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 B1 PIC 1 VALUE B"".
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
