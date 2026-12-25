      *>--- conformance-case
      *> id: 2002-SR-13_16_47_2-3
      *> rules: [SR-13.18.49.3-3, 2014-SR-13.18.49.2-3,
      *>    2002-SR-13.16.47.2-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: same_as_not_the_enclosing_group
      *> source-format: fixed
      *>---
      *> §2002:13.16.47.2 SR3 (SAME AS clause). A refusal: the rule
      *> forbids line 7 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL1557 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SAMEAS3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GRP-A.
          05 A-1 PIC X.
<<        05 A-2 SAME AS GRP-A.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
