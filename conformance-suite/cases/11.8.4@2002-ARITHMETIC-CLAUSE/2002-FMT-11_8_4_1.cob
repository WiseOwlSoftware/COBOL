      *>--- conformance-case
      *> id: 2002-FMT-11_8_4_1
      *> rules: [2002-FMT-11.8.4.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:11.8.4.1 (ARITHMETIC clause). A refusal: the rule forbids
      *> line 4 of the program below, and WiseOwl refuses it at 2002
      *> with COBOL5506 there; a compiler that accepts it fails. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ARITH01.
       OPTIONS.
           ARITHMETIC IS FAST.
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
