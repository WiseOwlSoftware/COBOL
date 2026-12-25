      *>--- conformance-case
      *> id: 2002-SR-13_16_61_2-5
      *> rules: [2002-SR-13.16.61.2-5, 2014-SR-13.18.63.2-5,
      *>    SR-13.18.63.3-5]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2002-SR-13_16_61_2-5-legal
      *> source-format: fixed
      *>---
      *> §2002:13.16.61.2 SR5 (VALUE clause). A refusal: the rule
      *> forbids line 5 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL0898 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATVAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 X PIC N(3) VALUE "ABC".
       PROCEDURE DIVISION.
           DISPLAY X.
           STOP RUN.
