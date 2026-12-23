      *>--- conformance-case
      *> id: 2014-SR-14_5-p6
      *> rules: [2014-SR-14.5-p6]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.5 p6 (Procedure division). A refusal: the rule forbids
      *> line 6 of the program below, and WiseOwl refuses it at 2014
      *> with COBOL0001 there; a compiler that accepts it fails. Placed
      *> from written and run by inventory-2014 r32 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SNST.
       PROCEDURE DIVISION.
       M-P.
           DISPLAY "A".
           .
           STOP RUN.
