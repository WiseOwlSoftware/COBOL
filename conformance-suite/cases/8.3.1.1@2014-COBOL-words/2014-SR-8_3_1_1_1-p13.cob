      *>--- conformance-case
      *> id: 2014-SR-8_3_1_1_1-p13
      *> rules: [2014-SR-8.3.1.1.1-p13, 2002-SR-8.3.1.1.1-p13]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [2002, 2014]}
      *> control: 2014-SR-8_3_1_1_1-p13-control
      *>---
      *> §2014:8.3.1.1.1 p13 (COBOL words). A refusal: the rule forbids
      *> line 4 of the program below, and WiseOwl refuses it at 2014
      *> with COBOL1794 there; a compiler that accepts it fails. Placed
      *> from written and run by inventory-2014 r27 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> The AS phrase takes the externalized name, a literal; the
      *> line with AS SUBX (a word) is the one violation.
       IDENTIFICATION DIVISION.
<<     PROGRAM-ID. ASWORD AS SUBX.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "RUN"
           STOP RUN.
