      *>--- conformance-case
      *> id: 2002-SR-6_3_1-p3-2
      *> rules: [2002-SR-6.3.1-p3, 2014-SR-6.4.1-p3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:6.3.1 p3 (Free-form reference format). A refusal: the
      *> rule forbids line 5 of the program below, and WiseOwl refuses
      *> it at 2002 with COBOL1641 there; a compiler that accepts it
      *> fails. Placed from written and run by inventory-2002 w3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SPLITSEP.
       PROCEDURE DIVISION.
       >>SOURCE FORMAT IS FREE
REPLACE =
= "A" ==
"B" ==.
DISPLAY "A".
STOP RUN.
