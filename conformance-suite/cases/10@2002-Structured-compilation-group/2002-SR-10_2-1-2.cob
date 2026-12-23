      *>--- conformance-case
      *> id: 2002-SR-10_2-1-2
      *> rules: [2002-SR-10.2-1, 2014-SR-10.3-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:10.2 SR1 (Structured compilation group). A refusal: the
      *> rule forbids line 1 of the program below, and WiseOwl refuses
      *> it at 2002 with COBOL0001 there; a compiler that accepts it
      *> fails. Placed from written and run by inventory-2002 w2 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       ENVIRONMENT DIVISION.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ORDEF.
       PROCEDURE DIVISION.
           DISPLAY "ORDER OK"
           STOP RUN.
