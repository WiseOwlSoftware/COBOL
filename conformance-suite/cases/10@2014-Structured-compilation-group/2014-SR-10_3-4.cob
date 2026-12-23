      *>--- conformance-case
      *> id: 2014-SR-10_3-4
      *> rules: [2014-SR-10.3-4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:10.3 SR4 (Structured compilation group). A refusal: the
      *> rule forbids line 6 of the program below, and WiseOwl refuses
      *> it at 2014 with COBOL0001 there; a compiler that accepts it
      *> fails. Placed from written and run by inventory-2014 r8 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ORDEP.
       PROCEDURE DIVISION.
           DISPLAY "ORDER OK"
           STOP RUN.
       ENVIRONMENT DIVISION.
       END PROGRAM ORDEP.
