      *>--- conformance-case
      *> id: 2014-SR-14_9_28_2-1
      *> rules: [2014-SR-14.9.28.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.28.2 SR1 (RAISE statement). A refusal: the rule
      *> forbids line 5 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL0878 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r19 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR1A.
       PROCEDURE DIVISION.
       M.
           RAISE EXCEPTION EC-FLOW-COMMIT
           STOP RUN.
