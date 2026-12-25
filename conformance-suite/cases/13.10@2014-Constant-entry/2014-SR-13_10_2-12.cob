      *>--- conformance-case
      *> id: 2014-SR-13_10_2-12
      *> rules: [2014-SR-13.10.2-12, SR-13.10.3-12]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: 2014-SR-13_10_2-12-ok
      *> requires: [A.4.5]
      *> source-format: fixed
      *>---
      *> §2014:13.10.2 SR12 (Constant entry). A refusal: the rule
      *> forbids line 6 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1547 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r10 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X DYNAMIC LENGTH.
<<     01 K CONSTANT AS LENGTH OF W.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
