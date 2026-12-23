      *>--- conformance-case
      *> id: 2014-FMT-7_3_18_1
      *> rules: [2014-FMT-7.3.18.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:7.3.18.1 (PROPAGATE directive). A refusal: the rule
      *> forbids line 1 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1911 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r37 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>PROPAGATE MAYBE
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PROPD.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
