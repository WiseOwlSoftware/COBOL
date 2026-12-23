      *>--- conformance-case
      *> id: 2014-FMT-11_9_5_1-3
      *> rules: [2014-FMT-11.9.5.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:11.9.5.1 (DEFAULT ROUNDED clause). A refusal: the rule
      *> forbids line 4 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL5506 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RF007.
       OPTIONS.
           DEFAULT ROUNDED MODE IS.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "X"
           STOP RUN.
