      *>--- conformance-case
      *> id: 2014-FMT-7_3_12_1-2
      *> rules: [2014-FMT-7.3.12.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:7.3.12.1 (FLAG-85 directive). A refusal: the rule forbids
      *> line 1 of the program below, and WiseOwl refuses it at 2014
      *> with COBOL1622 there; a compiler that accepts it fails. Placed
      *> from written and run by inventory-2014 r37 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>FLAG-85 MOVE SET MOVE ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FLGR.
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
