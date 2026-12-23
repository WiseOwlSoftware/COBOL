      *>--- conformance-case
      *> id: 2014-SR-6_4_1-p3-3
      *> rules: [2014-SR-6.4.1-p3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:6.4.1 p3 (Free-form reference format). A refusal: the
      *> rule forbids line 8 of the program below, and WiseOwl refuses
      *> it at 2014 with COBOL2269 there; a compiler that accepts it
      *> fails. Placed from written and run by inventory-2014 r26 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> portable: unverified
       >>SOURCE FORMAT IS FREE
IDENTIFICATION DIVISION.
PROGRAM-ID. D03I.
DATA DIVISION.
WORKING-STORAGE SECTION.
PROCEDURE DIVISION.
    DISPLAY "A" *
> note
    .
STOP RUN.
