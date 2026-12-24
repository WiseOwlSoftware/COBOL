      *>--- conformance-case
      *> id: 2002-FMT-7_2_14_1-2
      *> rules: [2002-FMT-7.2.14.1,
      *>    2014-FMT-7.3.15.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7.2.14.1 (LEAP-SECOND directive). A refusal: the rule
      *> forbids line 2 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL1911 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2002 w2 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> REFUSED draft: MAYBE is neither ON nor OFF (expected.outcome: refused, line 8).
       >>LEAP-SECOND MAYBE
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LP.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
