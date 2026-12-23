      *>--- conformance-case
      *> id: 2002-SR-14_4-p6-2
      *> rules: [2002-SR-14.4-p6, 2014-SR-14.5-p6]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.4 p6 (Procedure division). A refusal: the rule forbids
      *> line 7 of the program below, and WiseOwl refuses it at 2002
      *> with COBOL0307 there; a compiler that accepts it fails. Placed
      *> from written and run by inventory-2002 w4 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NOPERIOD.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "A".
           DISPLAY "B"
           STOP RUN END PROGRAM NOPERIOD.
