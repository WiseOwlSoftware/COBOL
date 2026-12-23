      *>--- conformance-case
      *> id: 2002-FMT-14_8_28_1
      *> rules: [2002-FMT-14.8.28.1, 2014-FMT-14.9.28.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.28.1 (RAISE statement). A refusal: the rule forbids
      *> line 5 of the program below, and WiseOwl refuses it at 2002
      *> with COBOL0001 there; a compiler that accepts it fails. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RAISETST.
       PROCEDURE DIVISION.
           DISPLAY "START".
           RAISE.
           STOP RUN.
