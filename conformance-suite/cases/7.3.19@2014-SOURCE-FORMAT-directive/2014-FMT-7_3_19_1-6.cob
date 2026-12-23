      *>--- conformance-case
      *> id: 2014-FMT-7_3_19_1-6
      *> rules: [2014-FMT-7.3.19.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:7.3.19.1 (SOURCE FORMAT directive). A refusal: the rule
      *> forbids line 1 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1911 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r52 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>SOURCE FORMAT IS
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PROPD.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
