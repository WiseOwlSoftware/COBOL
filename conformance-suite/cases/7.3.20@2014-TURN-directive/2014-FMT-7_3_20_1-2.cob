      *>--- conformance-case
      *> id: 2014-FMT-7_3_20_1-2
      *> rules: [2014-FMT-7.3.20.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:7.3.20.1 (TURN directive). A refusal: the rule forbids
      *> line 5 of the program below, and WiseOwl refuses it at 2014
      *> with COBOL0718 there; a compiler that accepts it fails. Placed
      *> from written and run by inventory-2014 r37 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TURNY.
       PROCEDURE DIVISION.
       MAIN-PARA.
       >>TURN CHECKING ON
           DISPLAY "OK"
           STOP RUN.
